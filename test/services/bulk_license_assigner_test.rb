require "test_helper"

class BulkLicenseAssignerTest < ActiveSupport::TestCase
  def setup
    @account = Account.create!(name: "A")
    @product = Product.create!(name: "P1", description: "desc")
    @subscription = Subscription.create!(account: @account, product: @product, number_of_licenses: 2, issued_at: Time.now, expires_at: 1.day.from_now)
    @u1 = User.create!(name: "U1", email: "u1@example.com", account: @account)
    @u2 = User.create!(name: "U2", email: "u2@example.com", account: @account)
    @u3 = User.create!(name: "U3", email: "u3@example.com", account: @account)
  end

  test "assigns up to available licenses" do
    result = BulkLicenseAssigner.new(account: @account, product_id: @product.id, user_ids: [ @u1.id, @u2.id, @u3.id ]).call
    assert result.success?
    assert_equal 2, result.assigned.size
    assert_equal 2, @account.license_assignments.where(product: @product).count
  end

  test "fails entirely when no subscription" do
    other_product = Product.create!(name: "P2", description: "d")
    result = BulkLicenseAssigner.new(account: @account, product_id: other_product.id, user_ids: [ @u1.id ]).call
    assert_not result.success?
    assert_equal 0, result.assigned.size
    assert_includes result.errors, "No subscription for this product on the account"
  end

  test "does not assign duplicate license" do
    BulkLicenseAssigner.new(account: @account, product_id: @product.id, user_ids: [ @u1.id ]).call
    result = BulkLicenseAssigner.new(account: @account, product_id: @product.id, user_ids: [ @u1.id ]).call
    assert result.errors.any?
    assert_equal 1, @account.license_assignments.where(product: @product, user: @u1).count
  end
end
