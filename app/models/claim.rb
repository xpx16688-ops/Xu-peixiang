class Claim < ApplicationRecord
  STATUSES = %w[pending approved rejected].freeze

  belongs_to :item
  belongs_to :claimant, class_name: "User", inverse_of: :claims

  validates :message, presence: true
  validates :status, inclusion: { in: STATUSES }
end
