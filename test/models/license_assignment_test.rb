require "test_helper"

class LicenseAssignmentTest < ActiveSupport::TestCase
  test "cannot exceed subscription licenses" do
    account = Account.create!(name: "A")
    product = Product.create!(name: "P")
    Subscription.create!(account: account, product: product, number_of_licenses: 1, issued_at: Time.current, expires_at: 1.day.from_now)
    user1 = account.users.create!(name: "U1", email: "u1@example.com")
    user2 = account.users.create!(name: "U2", email: "u2@example.com")

    la1 = LicenseAssignment.create(account: account, user: user1, product: product)
    assert la1.persisted?

    la2 = LicenseAssignment.new(account: account, user: user2, product: product)
    assert_not la2.valid?
    assert_includes la2.errors.full_messages, "No available licenses for this product"
  end
end

