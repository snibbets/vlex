require "test_helper"

class UserEmailUniquenessFlashTest < ActionDispatch::IntegrationTest
  def setup
    @account = Account.create!(name: "Acct")
    @user = @account.users.create!(name: "Jane", email: "jane@example.com")
  end

  test "duplicate email shows styled alert bar" do
    post account_users_path(@account), params: { user: { name: "Other", email: "jane@example.com" } }
    assert_response :unprocessable_entity
    assert_includes @response.body, 'class="alert-bar"'
    assert_includes @response.body, "Email has already been taken"
  end
end
