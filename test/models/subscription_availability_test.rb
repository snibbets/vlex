require "test_helper"

class SubscriptionAvailabilityTest < ActiveSupport::TestCase
  test "available_licenses decrements when assignments added" do
    account = Account.create!(name: "A")
    product = Product.create!(name: "P")
    sub = Subscription.create!(account: account, product: product, number_of_licenses: 2, issued_at: Time.current, expires_at: 1.day.from_now)
    assert_equal 2, sub.available_licenses
    u1 = account.users.create!(name: "U1", email: "u1@example.com")
    LicenseAssignment.create!(account: account, user: u1, product: product)
    assert_equal 1, sub.available_licenses
  end
end

