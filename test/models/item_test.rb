require "test_helper"

class ItemTest < ActiveSupport::TestCase
  test "is valid with the required attributes" do
    item = Item.new(
      user: users(:maya),
      title: "Missing notebook",
      description: "Blue notebook with lecture notes.",
      kind: "lost",
      category: "Books",
      location: "Room B204",
      occurred_on: Date.new(2026, 12, 18),
      status: "open"
    )

    assert item.valid?
  end

  test "requires the descriptive fields" do
    item = Item.new(user: users(:maya))

    assert_not item.valid?
    %i[title description category location occurred_on].each do |field|
      assert_includes item.errors[field], "can't be blank"
    end
  end

  test "rejects an unknown kind" do
    item = items(:umbrella)
    item.kind = "borrowed"

    assert_not item.valid?
    assert_includes item.errors[:kind], "is not included in the list"
  end

  test "rejects an unknown status" do
    item = items(:umbrella)
    item.status = "closed"

    assert_not item.valid?
    assert_includes item.errors[:status], "is not included in the list"
  end

  test "belongs to a user and has many claims" do
    item = items(:umbrella)

    assert_equal users(:maya), item.user
    assert_includes item.claims, claims(:umbrella_sighting)
  end
end
