require "bcrypt"
require "securerandom"

class AddPasswordDigestToUsers < ActiveRecord::Migration[8.1]
  def up
    add_column :users, :password_digest, :string

    placeholder = BCrypt::Password.create(SecureRandom.hex(32)).to_s
    execute "UPDATE users SET password_digest = #{connection.quote(placeholder)} WHERE password_digest IS NULL"

    change_column_null :users, :password_digest, false
  end

  def down
    remove_column :users, :password_digest
  end
end
