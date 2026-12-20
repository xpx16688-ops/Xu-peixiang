class SetForeignKeyOnDelete < ActiveRecord::Migration[8.1]
  def up
    remove_foreign_key :claims, :items
    remove_foreign_key :claims, column: :claimant_id
    remove_foreign_key :items, :users

    add_foreign_key :claims, :items, on_delete: :cascade
    add_foreign_key :claims, :users, column: :claimant_id, on_delete: :cascade
    add_foreign_key :items, :users, on_delete: :cascade
  end

  def down
    remove_foreign_key :claims, :items
    remove_foreign_key :claims, column: :claimant_id
    remove_foreign_key :items, :users

    add_foreign_key :claims, :items
    add_foreign_key :claims, :users, column: :claimant_id
    add_foreign_key :items, :users
  end
end
