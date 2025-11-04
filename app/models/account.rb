class Account < ApplicationRecord
  has_many :users, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :license_assignments, dependent: :destroy

  validates :name, presence: true

  def license_usage_for(product)
    subscription = subscriptions.find_by(product: product)
    return { available: 0, used: 0 } unless subscription
    used = license_assignments.where(product: product).count
    { available: subscription.number_of_licenses - used, used: used, total: subscription.number_of_licenses }
  end
end

