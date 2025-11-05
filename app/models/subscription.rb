class Subscription < ApplicationRecord
  belongs_to :account
  belongs_to :product

  validates :number_of_licenses, numericality: { only_integer: true, greater_than: 0 }
  validates :issued_at, :expires_at, presence: true
  validates :product_id, uniqueness: { scope: :account_id, message: "is already subscribed for this account" }
  validate :expiration_after_issue

  def expiration_after_issue
    return unless issued_at && expires_at
    errors.add(:expires_at, "must be after issued_at") if expires_at <= issued_at
  end

  def available_licenses
    number_of_licenses - account.license_assignments.where(product: product).count
  end
end
