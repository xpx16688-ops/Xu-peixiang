class Item < ApplicationRecord
  KINDS = %w[lost found].freeze
  STATUSES = %w[open claimed resolved].freeze

  belongs_to :user
  has_many :claims, dependent: :destroy

  validates :title, :description, :category, :location, :occurred_on, presence: true
  validates :kind, inclusion: { in: KINDS }
  validates :status, inclusion: { in: STATUSES }

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
  scope :oldest_first, -> { order(created_at: :asc, id: :asc) }
end
