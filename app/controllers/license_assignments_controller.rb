class LicenseAssignmentsController < ApplicationController
  before_action :set_account

  def index
    @products = @account.subscriptions.includes(:product).map(&:product)
    @users = @account.users.order(:name)
    @license_assignments = @account.license_assignments.includes(:user, :product)
  end

  def create
    @license_assignment = @account.license_assignments.build(license_assignment_params)
    if @license_assignment.save
      redirect_to account_license_assignments_path(@account), notice: "License assigned"
    else
      flash[:alert] = @license_assignment.errors.full_messages.to_sentence
      redirect_to account_license_assignments_path(@account)
    end
  end

  def destroy
    la = @account.license_assignments.find(params[:id])
    la.destroy
    redirect_to account_license_assignments_path(@account), notice: "License unassigned"
  end

  def bulk_assign
    product = Product.find(params[:product_id])
    user_ids = Array(params[:user_ids]).map(&:to_i)
    successes = []
    failures = []
    user_ids.each do |uid|
      la = @account.license_assignments.build(user_id: uid, product_id: product.id)
      if la.save
        successes << uid
      else
        failures << { user_id: uid, errors: la.errors.full_messages }
      end
    end
    if failures.empty?
      flash[:notice] = "Assigned #{successes.size} licenses"
    else
      flash[:alert] = "Partial success. Failures: #{failures.map { |f| "User #{f[:user_id]}: #{f[:errors].join(', ')}" }.join(' | ')}"
    end
    redirect_to account_license_assignments_path(@account)
  end

  def bulk_unassign
    product = Product.find(params[:product_id])
    user_ids = Array(params[:user_ids]).map(&:to_i)
    @account.license_assignments.where(product: product, user_id: user_ids).delete_all
    flash[:notice] = "Unassigned #{user_ids.size} licenses"
    redirect_to account_license_assignments_path(@account)
  end

  private

  def set_account
    @account = Account.find(params[:account_id])
  end

  def license_assignment_params
    params.require(:license_assignment).permit(:user_id, :product_id)
  end
end

