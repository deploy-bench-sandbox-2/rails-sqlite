class Entry < ApplicationRecord
  scope :latest, -> { order(created_at: :desc).limit(100) }

  validates :name, presence: true, length: { maximum: 80 }
  validates :message, presence: true, length: { maximum: 1000 }
end
