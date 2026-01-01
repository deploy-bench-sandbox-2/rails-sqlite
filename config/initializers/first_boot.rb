Rails.application.config.after_initialize do
  if BootRecord.table_exists? && !BootRecord.exists?
    BootRecord.create!(first_boot_at: Time.current)
  end
rescue ActiveRecord::ActiveRecordError
  nil
end
