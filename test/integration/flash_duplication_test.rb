require "test_helper"

class FlashDuplicationTest < ActionDispatch::IntegrationTest
  def setup
    @account = Account.create!(name: "Acct")
    @product = Product.create!(name: "Prod", description: "Desc")
    Subscription.create!(account: @account, product: @product, number_of_licenses: 1, issued_at: Time.current, expires_at: 1.day.from_now)
    @user = User.create!(account: @account, name: "User1", email: "user1@example.com")
  end

  test "user creation success flash appears once" do
    post account_users_path(@account), params: { user: { name: "U2", email: "user2@example.com" } }
    follow_redirect!
    assert_response :success
    segment = @response.body.split("<h1>Users").first
    assert_equal 1, segment.scan("notice-bar").size, "Expected single layout notice-bar before content"
  end

  test "user creation error flash appears once" do
    post account_users_path(@account), params: { user: { name: "Dup", email: @user.email } }
    assert_response :unprocessable_entity
    segment = @response.body.split("<h1>Add User").first
    assert_equal 1, segment.scan("alert-bar").size, "Expected single layout alert-bar before form"
  end

  test "subscription creation success flash appears once" do
    post account_subscriptions_path(@account), params: { subscription: { product_id: @product.id, number_of_licenses: 1, issued_at: Time.current, expires_at: 2.days.from_now } }
    follow_redirect!
    assert_response :success
    assert_equal 1, @response.body.scan("notice-bar").size, "Expected single notice-bar on subscriptions index"
  end

  test "subscription creation error flash appears once" do
    post account_subscriptions_path(@account), params: { subscription: { product_id: @product.id, number_of_licenses: 0, issued_at: Time.current, expires_at: 2.days.from_now } }
    assert_response :unprocessable_entity
    assert_equal 1, @response.body.scan("alert-bar").size, "Expected single alert-bar on subscriptions new"
  end
end
