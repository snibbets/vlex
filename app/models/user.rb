class User < ApplicationRecord
  belongs_to :account
  has_many :license_assignments, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
end

