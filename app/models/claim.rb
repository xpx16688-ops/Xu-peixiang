class Claim < ApplicationRecord
  STATUSES = %w[pending approved rejected].freeze

  belongs_to :item
  belongs_to :claimant, class_name: "User", inverse_of: :claims

  validates :message, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :claimant_id, uniqueness: { scope: :item_id, message: "has already submitted a claim for this item" }

  validate :claimant_is_not_item_owner

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
  scope :oldest_first, -> { order(created_at: :asc, id: :asc) }

  private

  def claimant_is_not_item_owner
    return if item.blank? || claimant_id.blank?

    errors.add(:claimant_id, "can't be the item owner") if item.user_id == claimant_id
  end
end
