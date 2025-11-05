class SubscriptionsController < ApplicationController
  before_action :set_account

  def index
    @subscriptions = @account.subscriptions.includes(:product)
    @products = Product.all.order(:name)
  end

  def new
    @subscription = @account.subscriptions.build(issued_at: Time.current, expires_at: 1.year.from_now)
    @products = Product.where.not(id: @account.subscriptions.select(:product_id)).order(:name)
  end

  def create
    @subscription = @account.subscriptions.build(subscription_params)
    if @subscription.save
      redirect_to account_subscriptions_path(@account), notice: "Subscription added"
    else
      @products = Product.where.not(id: @account.subscriptions.select(:product_id)).order(:name)
      flash.now[:alert] = @subscription.errors.full_messages.to_sentence
      render :new, status: :unprocessable_entity
    end
  rescue ActiveRecord::RecordNotUnique
    @products = Product.where.not(id: @account.subscriptions.select(:product_id)).order(:name)
    flash.now[:alert] = "Product is already subscribed for this account"
    render :new, status: :unprocessable_entity
  end

  private

  def set_account
    @account = Account.find(params[:account_id])
  end

  def subscription_params
    params.require(:subscription).permit(:product_id, :number_of_licenses, :issued_at, :expires_at)
  end
end
