require "test_helper"

class LicenseUnassignMessagesTest < ActionDispatch::IntegrationTest
  def setup
    @account = Account.create!(name: "Acct")
    @product = Product.create!(name: "Prod", description: "D")
    Subscription.create!(account: @account, product: @product, number_of_licenses: 2, issued_at: Time.current, expires_at: 1.day.from_now)
    @u1 = User.create!(account: @account, name: "U1", email: "u1@example.com")
    @u2 = User.create!(account: @account, name: "U2", email: "u2@example.com")
  end

  test "unassign when no licenses exist shows zero message" do
    delete bulk_unassign_account_license_assignments_path(@account), params: { product_id: @product.id, user_ids: [ @u1.id ] }
    follow_redirect!
    assert_response :success
    assert_includes @response.body, "No licenses were unassigned"
  end

  test "unassign only removes existing assignments and counts accurately" do
    # Assign license to u1 only
    post account_license_assignments_path(@account), params: { license_assignment: { user_id: @u1.id, product_id: @product.id } }
    follow_redirect!
    delete bulk_unassign_account_license_assignments_path(@account), params: { product_id: @product.id, user_ids: [ @u1.id, @u2.id ] }
    follow_redirect!
    assert_response :success
    assert_includes @response.body, "Unassigned 1 license"
    # Ensure second unassign shows zero message now
    delete bulk_unassign_account_license_assignments_path(@account), params: { product_id: @product.id, user_ids: [ @u1.id, @u2.id ] }
    follow_redirect!
    assert_includes @response.body, "No licenses were unassigned"
  end
end
