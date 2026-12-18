class CreateClaims < ActiveRecord::Migration[8.1]
  def change
    create_table :claims do |t|
      t.references :item, null: false, foreign_key: true
      t.references :claimant, null: false, foreign_key: { to_table: :users }
      t.text :message, null: false
      t.string :status, null: false, default: "pending"

      t.timestamps
    end

    add_index :claims, [ :item_id, :claimant_id ]
    add_check_constraint :claims, "status IN ('pending', 'approved', 'rejected')", name: "claims_status_check"
  end
end
