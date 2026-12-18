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
end
