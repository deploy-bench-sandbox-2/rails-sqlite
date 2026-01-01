class BootRecord < ApplicationRecord
  def self.first_boot_at
    first&.first_boot_at
  end
end
