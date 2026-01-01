class CreateBootRecords < ActiveRecord::Migration[8.1]
  def change
    create_table :boot_records do |t|
      t.datetime :first_boot_at, null: false
    end
  end
end
