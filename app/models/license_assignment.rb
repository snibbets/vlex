class LicenseAssignment < ApplicationRecord
  belongs_to :account
  belongs_to :user
  belongs_to :product

  validates :user_id, uniqueness: { scope: [ :account_id, :product_id ], message: "already has a license for this product" }
  validate :subscription_exists_for_account_product
  validate :license_available
  validate :user_belongs_to_account

  def subscription_exists_for_account_product
    unless account.subscriptions.exists?(product: product)
      errors.add(:base, "No subscription for this product on the account")
    end
  end

  def license_available
    return if errors.any? # Skip if subscription missing
    subscription = account.subscriptions.find_by(product: product)
    return unless subscription
    used = account.license_assignments.where(product: product).count
    if used >= subscription.number_of_licenses
      errors.add(:base, "No available licenses for this product")
    end
  end

  def user_belongs_to_account
    errors.add(:user_id, "must belong to account") unless user.account_id == account_id
  end
end
