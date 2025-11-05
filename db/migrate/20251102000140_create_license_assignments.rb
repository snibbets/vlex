class CreateLicenseAssignments < ActiveRecord::Migration[8.1]
  def change
    create_table :license_assignments do |t|
      t.references :account, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.timestamps
    end
    add_index :license_assignments, [ :account_id, :user_id, :product_id ], unique: true, name: "idx_unique_license_assignment"
  end
end
