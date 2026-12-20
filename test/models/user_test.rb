require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "is valid with a name, email, and role" do
    user = User.new(
      name: "Test Student",
      email: "test@example.edu",
      role: "student",
      password: "password123",
      password_confirmation: "password123"
    )

    assert user.valid?
  end

  test "normalizes the email address before validation" do
    user = User.create!(
      name: "Test Student",
      email: " Test@Example.EDU ",
      role: "student",
      password: "password123",
      password_confirmation: "password123"
    )

    assert_equal "test@example.edu", user.email
  end

  test "rejects a duplicate email regardless of case" do
    user = User.new(
      name: "Another Maya",
      email: "MAYA@example.edu",
      role: "student",
      password: "password123",
      password_confirmation: "password123"
    )

    assert_not user.valid?
    assert_includes user.errors[:email], "has already been taken"
  end

  test "rejects an unknown role" do
    user = User.new(
      name: "Test Admin",
      email: "admin@example.edu",
      role: "admin",
      password: "password123",
      password_confirmation: "password123"
    )

    assert_not user.valid?
    assert_includes user.errors[:role], "is not included in the list"
  end

  test "requires a name and an email" do
    user = User.new(
      name: "",
      email: "",
      role: "student",
      password: "password123",
      password_confirmation: "password123"
    )

    assert_not user.valid?
    assert_includes user.errors[:name], "can't be blank"
    assert_includes user.errors[:email], "can't be blank"
  end

  test "rejects an invalid email address" do
    user = User.new(
      name: "Bad Email",
      email: "not-an-email",
      role: "student",
      password: "password123",
      password_confirmation: "password123"
    )

    assert_not user.valid?
    assert_includes user.errors[:email], "is invalid"
  end

  test "rejects a missing role" do
    user = User.new(
      name: "No Role",
      email: "no-role@example.edu",
      role: nil,
      password: "password123",
      password_confirmation: "password123"
    )

    assert_not user.valid?
    assert_includes user.errors[:role], "is not included in the list"
  end

  test "database rejects a case-variant duplicate email" do
    assert_raises(ActiveRecord::RecordNotUnique) do
      User.insert_all!([
        {
          name: "Duplicate Maya",
          email: "MAYA@example.edu",
          role: "student",
          password_digest: BCrypt::Password.create("password123").to_s,
          created_at: Time.current,
          updated_at: Time.current
        }
      ])
    end
  end

  test "destroying a user removes their items and claims" do
    assert_difference "Item.count", -1 do
      assert_difference "Claim.count", -2 do
        users(:maya).destroy!
      end
    end
  end

  test "requires a password on creation" do
    user = User.new(name: "No Password", email: "no-password@example.edu", role: "student")

    assert_not user.valid?
    assert_includes user.errors[:password], "can't be blank"
  end

  test "rejects a password shorter than eight characters" do
    user = User.new(
      name: "Short Password",
      email: "short@example.edu",
      role: "student",
      password: "short",
      password_confirmation: "short"
    )

    assert_not user.valid?
    assert_includes user.errors[:password], "is too short (minimum is 8 characters)"
  end

  test "authenticates with the correct password" do
    user = User.create!(
      name: "Auth User",
      email: "auth@example.edu",
      role: "student",
      password: "password123",
      password_confirmation: "password123"
    )

    assert user.authenticate("password123")
    assert_not user.authenticate("wrong-password")
  end

  test "reports staff roles" do
    assert users(:desk).staff?
    assert_not users(:maya).staff?
  end

  test "database cascade removes owned items and claims when a user is deleted" do
    user = users(:liam)
    item_ids = user.items.pluck(:id)
    claim_ids = Claim.where(claimant_id: user.id).or(Claim.where(item_id: item_ids)).pluck(:id)
    assert_not_empty item_ids
    assert_not_empty claim_ids

    User.where(id: user.id).delete_all

    assert_empty Item.where(id: item_ids)
    assert_empty Claim.where(id: claim_ids)
  end
end
