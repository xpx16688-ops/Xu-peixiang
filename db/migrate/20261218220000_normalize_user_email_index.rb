class NormalizeUserEmailIndex < ActiveRecord::Migration[8.1]
  def change
    remove_index :users, :email
    add_index :users, "lower(trim(email))", unique: true, name: "index_users_on_normalized_email"
  end
end
