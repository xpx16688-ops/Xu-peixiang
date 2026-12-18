class NormalizeUserEmailIndex < ActiveRecord::Migration[8.1]
  def up
    remove_index :users, :email
    add_index :users, "lower(trim(email))", unique: true, name: "index_users_on_normalized_email"
  end

  def down
    remove_index :users, name: "index_users_on_normalized_email"
    add_index :users, :email, unique: true
  end
end
