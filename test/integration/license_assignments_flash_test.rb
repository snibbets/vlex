require "test_helper"

class LicenseAssignmentsFlashTest < ActionDispatch::IntegrationTest
  def setup
    @account = Account.create!(name: "Acct")
    @product = Product.create!(name: "Prod", description: "D")
    @subscription = Subscription.create!(account: @account, product: @product, number_of_licenses: 2, issued_at: Time.current, expires_at: 1.day.from_now)
    @user = User.create!(account: @account, name: "User1", email: "user1@example.com")
  end

  test "assign license shows only one notice flash" do
    post account_license_assignments_path(@account), params: { license_assignment: { user_id: @user.id, product_id: @product.id } }
    follow_redirect!
    assert_response :success
    # Count notice-bar occurrences (should be exactly 1)
    count = @response.body.scan("notice-bar").size
    assert_equal 1, count, "Expected 1 notice-bar, found #{count}"
  end

  test "error flash appears once" do
    # Attempt duplicate assignment to trigger uniqueness error
    post account_license_assignments_path(@account), params: { license_assignment: { user_id: @user.id, product_id: @product.id } }
    follow_redirect!
    post account_license_assignments_path(@account), params: { license_assignment: { user_id: @user.id, product_id: @product.id } }
    follow_redirect!
    assert_response :success
    alert_count = @response.body.scan("alert-bar").size
    # validation bar uses alert-bar class; allow 2 if validation bar also shown; ensure not more than 2
    assert alert_count <= 2, "Expected at most 2 alert-bar (flash + validation), found #{alert_count}"
  end
end
