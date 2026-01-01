require "tempfile"

class HealthController < ActionController::Base
  EXPECTED_MIGRATION = 20261202000003
  NONCE_PATTERN = /\A[A-Za-z0-9_-]{1,64}\z/

  def show
    nonce = params[:nonce]
    if nonce && !(nonce.is_a?(String) && nonce.match?(NONCE_PATTERN))
      return render json: { error: "invalid nonce" }, status: :bad_request
    end

    checks = {
      database: check_database,
      migrations: check_migrations,
      disk: check_disk
    }
    ok = checks.values.all? { |check| check[:ok] }
    echoed = nonce
    if nonce && checks[:database][:ok] && checks[:migrations][:ok]
      begin
        HealthProbe.delete_all
        HealthProbe.create!(nonce: nonce)
        echoed = HealthProbe.last.nonce
      rescue StandardError
        checks[:database] = { ok: false, detail: "nonce round trip failed" }
        ok = false
      end
    end

    render json: {
      app: "rails-sqlite",
      status: ok ? "ok" : "fail",
      checks: checks,
      nonce: echoed,
      first_boot_at: first_boot_at
    }, status: ok ? :ok : :service_unavailable
  end

  private

  def check_database
    value = ActiveRecord::Base.connection.select_value("SELECT 1")
    { ok: value == 1, detail: "select 1" }
  rescue StandardError
    { ok: false, detail: "database unreachable" }
  end

  def check_migrations
    context = ActiveRecord::Base.connection_pool.migration_context
    current = context.current_version
    pending = context.needs_migration?
    ok = !pending && current == EXPECTED_MIGRATION
    { ok: ok, detail: "current #{current}, expected #{EXPECTED_MIGRATION}, pending #{pending}" }
  rescue StandardError
    { ok: false, detail: "migration state unavailable" }
  end

  def check_disk
    directory = File.dirname(Rails.root.join(ENV.fetch("DATABASE_PATH", "storage/production.sqlite3")).to_s)
    token = SecureRandom.hex(8)
    Tempfile.create([ "health", ".tmp" ], directory) do |file|
      file.write(token)
      file.flush
      file.rewind
      { ok: file.read == token, detail: "data directory writable" }
    end
  rescue StandardError
    { ok: false, detail: "data directory not writable" }
  end

  def first_boot_at
    BootRecord.first_boot_at&.utc&.iso8601
  rescue StandardError
    nil
  end
end
