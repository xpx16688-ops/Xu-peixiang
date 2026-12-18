require "test_helper"

class ClaimTest < ActiveSupport::TestCase
  test "is valid with a message and a known status" do
    claim = Claim.new(
      item: items(:umbrella),
      claimant: users(:maya),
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
end
