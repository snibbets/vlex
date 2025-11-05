require "test_helper"

class FlashDuplicationTest < ActionDispatch::IntegrationTest
  def setup
    @account = Account.create!(name: "Acct")
    @product = Product.create!(name: "Prod", description: "Desc")
    @other_product = Product.create!(name: "Prod2", description: "Desc2")
    Subscription.create!(account: @account, product: @product, number_of_licenses: 1, issued_at: Time.current, expires_at: 1.day.from_now)
    @user = User.create!(account: @account, name: "User1", email: "user1@example.com")
  end

  def count_in_first_flash(html, css_class)
    block = html[/<div class="global-flash".*?>(.*?)<\/div>/m]
    return 0 unless block
    block.scan(/<div class="#{css_class}">/).size
  end

  test "user creation success flash appears once" do
    post account_users_path(@account), params: { user: { name: "U2", email: "user2@example.com" } }
    follow_redirect!
    assert_response :success
    success_notice_count = count_in_first_flash(@response.body, "notice-bar")
    assert_equal 1, success_notice_count
  end

  test "user creation error flash appears once" do
    post account_users_path(@account), params: { user: { name: "Dup", email: @user.email } }
    assert_response :unprocessable_entity
    error_alert_count = count_in_first_flash(@response.body, "alert-bar")
    assert_equal 1, error_alert_count
  end

  test "subscription creation success flash appears once" do
    post account_subscriptions_path(@account), params: { subscription: { product_id: @other_product.id, number_of_licenses: 1, issued_at: Time.current, expires_at: 2.days.from_now } }
    follow_redirect!
    assert_response :success
    subs_notice_count = count_in_first_flash(@response.body, "notice-bar")
    assert_equal 1, subs_notice_count
  end

  test "subscription creation error flash appears once" do
    post account_subscriptions_path(@account), params: { subscription: { product_id: @product.id, number_of_licenses: 0, issued_at: Time.current, expires_at: 2.days.from_now } }
    assert_response :unprocessable_entity
    subs_alert_count = count_in_first_flash(@response.body, "alert-bar")
    assert_equal 1, subs_alert_count
  end
end
