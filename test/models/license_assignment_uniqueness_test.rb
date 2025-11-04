require "test_helper"

class LicenseAssignmentUniquenessTest < ActiveSupport::TestCase
  test "cannot assign duplicate license to same user/product/account" do
    account = Account.create!(name: "A")
    product = Product.create!(name: "P")
    Subscription.create!(account: account, product: product, number_of_licenses: 2, issued_at: Time.current, expires_at: 1.day.from_now)
    user = account.users.create!(name: "U", email: "u@example.com")
    LicenseAssignment.create!(account: account, user: user, product: product)
    dup = LicenseAssignment.new(account: account, user: user, product: product)
    assert_not dup.valid?
    assert_includes dup.errors.full_messages, "User already has a license for this product"
  end
end
class CreateAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :accounts do |t|
      t.string :name, null: false
      t.timestamps
    end
  end
end

