class BulkLicenseAssigner
  Result = Struct.new(:assigned, :errors, :requested) do
    def success? = assigned.any?
    def partial? = success? && assigned.size < requested
  end

  def initialize(account:, product_id:, user_ids: [])
    @account = account
    @product = Product.find(product_id)
    @user_ids = user_ids.map(&:to_i).uniq
  end

  def call
    errs = []
    assigned = []
    subscription = @account.subscriptions.find_by(product: @product)
    unless subscription
      return Result.new([], [ "No subscription for this product on the account" ], @user_ids.size)
    end
    remaining = subscription.available_licenses
    if remaining <= 0
      return Result.new([], [ "No available licenses for this product" ], @user_ids.size)
    end

    users = User.where(id: @user_ids, account_id: @account.id)
    ActiveRecord::Base.transaction do
      users.each do |user|
        break if remaining <= 0
        la = @account.license_assignments.build(user: user, product: @product)
        if la.save
          assigned << la
          remaining -= 1
        else
          errs.concat(la.errors.full_messages)
        end
      end
      # If absolutely nothing assigned roll back to avoid partial side effects when all failed for validation other than capacity
      raise ActiveRecord::Rollback if errs.any? && assigned.empty?
    end

    if assigned.size < users.size && errs.none?
      errs << "Capacity limit reached: assigned #{assigned.size} of #{users.size} requested"
    end

    Result.new(assigned, errs, @user_ids.size)
  end
end
