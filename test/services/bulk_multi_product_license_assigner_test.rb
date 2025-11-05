require "test_helper"

class BulkMultiProductLicenseAssignerTest < ActiveSupport::TestCase
  def setup
    @account = Account.create!(name: "A")
    @p1 = Product.create!(name: "P1", description: "d1")
    @p2 = Product.create!(name: "P2", description: "d2")
    @p3 = Product.create!(name: "P3", description: "d3")
    Subscription.create!(account: @account, product: @p1, number_of_licenses: 2, issued_at: Time.now, expires_at: 1.day.from_now)
    Subscription.create!(account: @account, product: @p2, number_of_licenses: 1, issued_at: Time.now, expires_at: 1.day.from_now)
    # p3 intentionally no subscription
    @u1 = User.create!(name: "U1", email: "u1@example.com", account: @account)
    @u2 = User.create!(name: "U2", email: "u2@example.com", account: @account)
  end

  test "assigns across multiple products with capacity limits and reports errors" do
    service = BulkMultiProductLicenseAssigner.new(account: @account, product_ids: [ @p1.id, @p2.id, @p3.id ], user_ids: [ @u1.id, @u2.id ])
    result = service.call
    assert result.success?
    # Expected assignments: p1 gets 2 (u1,u2), p2 gets 1 (u1) capacity reached, p3 none (no subscription)
    assert_equal 3, result.assigned.size
    assert result.partial?
    assert result.errors.any?
    assert_includes result.errors, "Product #{@p3.id} has no subscription"
    assert result.errors.any? { |e| e.include?("Capacity limit reached") }
  end
end
