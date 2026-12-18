require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "is valid with a name, email, and role" do
    user = User.new(name: "Test Student", email: "test@example.edu", role: "student")

    assert user.valid?
  end

  test "normalizes the email address before validation" do
    user = User.create!(name: "Test Student", email: " Test@Example.EDU ", role: "student")

    assert_equal "test@example.edu", user.email
  end

  test "rejects a duplicate email regardless of case" do
    user = User.new(name: "Another Maya", email: "MAYA@example.edu", role: "student")

    assert_not user.valid?
    assert_includes user.errors[:email], "has already been taken"
  end

  test "rejects an unknown role" do
    user = User.new(name: "Test Admin", email: "admin@example.edu", role: "admin")

    assert_not user.valid?
    assert_includes user.errors[:role], "is not included in the list"
  end

  test "requires a name and an email" do
    user = User.new(name: "", email: "", role: "student")

    assert_not user.valid?
    assert_includes user.errors[:name], "can't be blank"
    assert_includes user.errors[:email], "can't be blank"
  end

  test "rejects an invalid email address" do
    user = User.new(name: "Bad Email", email: "not-an-email", role: "student")

    assert_not user.valid?
    assert_includes user.errors[:email], "is invalid"
  end

  test "rejects a missing role" do
    user = User.new(name: "No Role", email: "no-role@example.edu", role: nil)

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
end
