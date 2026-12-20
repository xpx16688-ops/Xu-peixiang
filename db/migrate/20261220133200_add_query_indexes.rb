class AddQueryIndexes < ActiveRecord::Migration[8.1]
  def change
    add_index :items, :status
    add_index :items, [ :created_at, :id ]
    add_index :claims, :status
    add_index :claims, [ :created_at, :id ]
  end
end
