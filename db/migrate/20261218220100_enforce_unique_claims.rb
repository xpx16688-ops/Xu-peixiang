class EnforceUniqueClaims < ActiveRecord::Migration[8.1]
  def change
    remove_index :claims, column: [ :item_id, :claimant_id ]
    add_index :claims, [ :item_id, :claimant_id ], unique: true
  end
end
