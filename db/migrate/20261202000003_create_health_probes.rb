class CreateHealthProbes < ActiveRecord::Migration[8.1]
  def change
    create_table :health_probes do |t|
      t.string :nonce, null: false
      t.datetime :updated_at, null: false
    end
  end
end
