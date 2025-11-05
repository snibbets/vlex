require "test_helper"

class SubscriptionUniquenessTest < ActionDispatch::IntegrationTest
  def setup
    @account = Account.create!(name: "Acct")
    @product = Product.create!(name: "Prod", description: "Desc")
    @product2 = Product.create!(name: "Prod2", description: "Desc2")
    Subscription.create!(account: @account, product: @product, number_of_licenses: 1, issued_at: Time.current, expires_at: 1.day.from_now)
  end

  test "new subscription form excludes already subscribed products" do
    get new_account_subscription_path(@account)
    assert_response :success
    refute_includes @response.body, ">Prod<", "Subscribed product should not appear in select"
    assert_includes @response.body, ">Prod2<", "Unsubscribed product should appear"
  end

  test "duplicate subscription shows validation error" do
    post account_subscriptions_path(@account), params: { subscription: { product_id: @product.id, number_of_licenses: 5, issued_at: Time.current, expires_at: 2.days.from_now } }
    assert_response :unprocessable_entity
    assert_includes @response.body, "already subscribed", "Should display uniqueness error message"
  end
end
