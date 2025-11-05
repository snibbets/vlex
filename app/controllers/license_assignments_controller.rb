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
    service = BulkLicenseAssigner.new(account: @account, product_id: params[:product_id], user_ids: Array(params[:user_ids]))
    result = service.call
    if result.success?
      if result.partial?
        flash[:alert] = ([ ("Assigned #{result.assigned.size} license#{result.assigned.size == 1 ? '' : 's'}"), *result.errors ]).join(" | ")
      else
        flash[:notice] = "Assigned #{result.assigned.size} license#{result.assigned.size == 1 ? '' : 's'}"
      end
    else
      flash[:alert] = result.errors.join(" | ")
    end
    redirect_to account_license_assignments_path(@account)
  end

  def bulk_unassign
    product = Product.find(params[:product_id])
    user_ids = Array(params[:user_ids]).map(&:to_i)
    scope = @account.license_assignments.where(product: product, user_id: user_ids)
    count = scope.delete_all
    flash[:notice] = unassign_message(count)
    redirect_to account_license_assignments_path(@account)
  end

  def bulk_multi_assign
    service = BulkMultiProductLicenseAssigner.new(account: @account, product_ids: Array(params[:product_ids]), user_ids: Array(params[:user_ids]))
    result = service.call
    if result.success?
      if result.partial?
        flash[:alert] = ([ "Assigned #{result.assigned.size} license#{result.assigned.size == 1 ? '' : 's'}", *result.errors ]).join(" | ")
      else
        flash[:notice] = "Assigned #{result.assigned.size} license#{result.assigned.size == 1 ? '' : 's'}"
      end
    else
      flash[:alert] = result.errors.join(" | ")
    end
    redirect_to account_license_assignments_path(@account)
  end

  def bulk_multi_unassign
    product_ids = Array(params[:product_ids]).map(&:to_i)
    user_ids = Array(params[:user_ids]).map(&:to_i)
    count = @account.license_assignments.where(product_id: product_ids, user_id: user_ids).delete_all
    flash[:notice] = unassign_message(count)
    redirect_to account_license_assignments_path(@account)
  end

  private

  def set_account
    @account = Account.find(params[:account_id])
  end

  def license_assignment_params
    params.require(:license_assignment).permit(:user_id, :product_id)
  end

  def unassign_message(count)
    return "No licenses were unassigned" if count.zero?
    "Unassigned #{count} license#{count == 1 ? '' : 's'}"
  end
end
