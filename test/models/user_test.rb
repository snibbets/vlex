require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "email uniqueness" do
    account = Account.create!(name: "A")
    account.users.create!(name: "One", email: "x@example.com")
    u2 = account.users.build(name: "Two", email: "x@example.com")
    assert_not u2.valid?
    assert_includes u2.errors[:email], "has already been taken"
  end
end

