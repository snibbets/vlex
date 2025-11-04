class AccountsController < ApplicationController
  def index
    @accounts = Account.all.order(:name)
  end

  def show
    @account = Account.find(params[:id])
    @users = @account.users.order(:name)
    @subscriptions = @account.subscriptions.includes(:product)
  end

  def new
    @account = Account.new
  end

  def create
    @account = Account.new(account_params)
    if @account.save
      redirect_to @account, notice: "Account created"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def account_params
    params.require(:account).permit(:name)
  end
end

