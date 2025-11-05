require "test_helper"

class SubscriptionFlashStylingTest < ActionDispatch::IntegrationTest
  def setup
    @account = Account.create!(name: "Acct")
    @product = Product.create!(name: "Prod", description: "desc")
  end

  test "invalid subscription shows styled alert bar" do
    post account_subscriptions_path(@account), params: { subscription: { product_id: @product.id, number_of_licenses: 0, issued_at: Time.current, expires_at: 1.day.from_now } }
    assert_response :unprocessable_entity
    assert_includes @response.body, 'class="alert-bar"'
    assert_includes @response.body, "Number of licenses must be greater than 0"
  end
end
