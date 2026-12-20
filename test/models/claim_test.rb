require "test_helper"

class ClaimTest < ActiveSupport::TestCase
  test "is valid with a message and a known status" do
    claim = Claim.new(
      item: items(:umbrella),
      claimant: users(:desk),
      message: "I think this is mine.",
      status: "pending"
    )

    assert claim.valid?
  end

  test "requires a message" do
    claim = Claim.new(item: items(:umbrella), claimant: users(:maya), message: "")

    assert_not claim.valid?
    assert_includes claim.errors[:message], "can't be blank"
  end

  test "rejects an unknown status" do
    claim = claims(:umbrella_sighting)
    claim.status = "waiting"

    assert_not claim.valid?
    assert_includes claim.errors[:status], "is not included in the list"
  end

  test "belongs to an item and a claimant" do
    claim = claims(:id_card_claim)

    assert_equal items(:id_card), claim.item
    assert_equal users(:maya), claim.claimant
  end

  test "requires an item and a claimant" do
    claim = Claim.new(message: "I think this is mine.", status: "pending")

    assert_not claim.valid?
    assert_includes claim.errors[:item], "must exist"
    assert_includes claim.errors[:claimant], "must exist"
  end

  test "defaults status to pending" do
    claim = Claim.create!(
      item: items(:umbrella),
      claimant: users(:desk),
      message: "A new claim from the front desk."
    )

    assert_equal "pending", claim.status
  end

  test "rejects a second claim from the same claimant for the same item" do
    existing = claims(:umbrella_sighting)
    duplicate = Claim.new(
      item: existing.item,
      claimant: existing.claimant,
      message: "Sending another claim for the same item.",
      status: "pending"
    )

    assert_not duplicate.valid?
    assert_includes duplicate.errors[:claimant_id], "has already submitted a claim for this item"
  end

  test "rejects the item owner claiming their own item" do
    claim = Claim.new(
      item: items(:umbrella),
      claimant: users(:maya),
      message: "This umbrella is mine.",
      status: "pending"
    )

    assert_not claim.valid?
    assert_includes claim.errors[:claimant_id], "can't be the item owner"
  end

  test "newest_first and oldest_first order by creation time and id" do
    timestamp = Time.zone.local(2026, 12, 20, 10, 0, 0)
    first = Claim.create!(
      item: items(:umbrella),
      claimant: users(:desk),
      message: "First tie claim.",
      status: "pending",
      created_at: timestamp,
      updated_at: timestamp
    )
    second = Claim.create!(
      item: items(:umbrella),
      claimant: users(:sam),
      message: "Second tie claim.",
      status: "pending",
      created_at: timestamp,
      updated_at: timestamp
    )
    ids = [ first.id, second.id ]

    assert_equal [ second.id, first.id ], Claim.where(id: ids).newest_first.pluck(:id)
    assert_equal [ first.id, second.id ], Claim.where(id: ids).oldest_first.pluck(:id)
  end
end
