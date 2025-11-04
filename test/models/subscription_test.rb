require "test_helper"

class SubscriptionTest < ActiveSupport::TestCase
  test "requires positive number_of_licenses" do
    s = Subscription.new(account: Account.new(name: "A"), product: Product.new(name: "P"), number_of_licenses: 0, issued_at: Time.current, expires_at: 1.day.from_now)
    assert_not s.valid?
    assert_includes s.errors[:number_of_licenses], "must be greater than 0"
  end
end
