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

  test "requires a user" do
    item = items(:umbrella)
    item.user = nil

    assert_not item.valid?
    assert_includes item.errors[:user], "must exist"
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

  test "newest_first returns the newest item first" do
    newer = Item.create!(
      user: users(:maya),
      title: "Newly listed item",
      description: "A newly listed item.",
      kind: "lost",
      category: "Accessories",
      location: "Main Library",
      occurred_on: Date.new(2026, 12, 18),
      status: "open",
      created_at: 1.hour.from_now,
      updated_at: 1.hour.from_now
    )

    assert_equal newer, Item.newest_first.first
  end

  test "newest_first and oldest_first use id as a deterministic tie-breaker" do
    timestamp = Time.zone.local(2026, 12, 20, 10, 0, 0)
    attributes = {
      user: users(:maya),
      description: "Tie-breaker item.",
      kind: "lost",
      category: "Books",
      location: "Annex",
      occurred_on: Date.new(2026, 12, 20),
      status: "open",
      created_at: timestamp,
      updated_at: timestamp
    }
    first = Item.create!(attributes.merge(title: "Tie item one"))
    second = Item.create!(attributes.merge(title: "Tie item two"))
    ids = [ first.id, second.id ]

    assert_equal [ second.id, first.id ], Item.where(id: ids).newest_first.pluck(:id)
    assert_equal [ first.id, second.id ], Item.where(id: ids).oldest_first.pluck(:id)
  end

  test "destroys its claims when destroyed" do
    assert_difference "Claim.count", -1 do
      items(:umbrella).destroy!
    end
  end

  test "database cascade removes claims when an item is deleted" do
    claim_id = claims(:umbrella_sighting).id

    Item.where(id: items(:umbrella).id).delete_all

    assert_nil Claim.find_by(id: claim_id)
  end
end
