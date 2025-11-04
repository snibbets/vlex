class Product < ApplicationRecord
  has_many :subscriptions, dependent: :destroy
  has_many :license_assignments, dependent: :destroy

  validates :name, presence: true
end

