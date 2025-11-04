class BulkMultiProductLicenseAssigner
  Result = Struct.new(:assigned, :errors, :requested) do
    def success? = assigned.any?
    def partial? = success? && assigned.size < requested
  end

  def initialize(account:, product_ids:, user_ids: [])
    @account = account
    @product_ids = product_ids.map(&:to_i).uniq
    @user_ids = user_ids.map(&:to_i).uniq
  end

  def call
    assigned = []
    errors = []
    requested = @product_ids.size * @user_ids.size
    users = User.where(id: @user_ids, account_id: @account.id).to_a
    products = Product.where(id: @product_ids).to_a

    products.each do |product|
      subscription = @account.subscriptions.find_by(product: product)
      unless subscription
        errors << "Product #{product.id} has no subscription"
        next
      end
      remaining = subscription.available_licenses
      if remaining <= 0
        errors << "Product #{product.name} has no available licenses"
        next
      end
      users.each do |user|
        break if remaining <= 0
        la = @account.license_assignments.build(user: user, product: product)
        if la.save
          assigned << la
          remaining -= 1
        else
          errors.concat(la.errors.full_messages.map { |m| "Product #{product.name} / User #{user.id}: #{m}" })
        end
      end
      if remaining <= 0 && users.any? { |u| @account.license_assignments.where(user: u, product: product).empty? }
        # Capacity reached; some users not assigned
        errors << "Capacity limit reached for #{product.name}: assigned #{subscription.number_of_licenses - remaining} of #{users.size} requested"
      end
    end

    Result.new(assigned, errors, requested)
  end
end
