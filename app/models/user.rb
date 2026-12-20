require "uri"

class User < ApplicationRecord
  ROLES = %w[student staff].freeze

  has_secure_password

  has_many :items, dependent: :destroy
  has_many :claims, foreign_key: :claimant_id, inverse_of: :claimant, dependent: :destroy

  before_validation :normalize_email

  validates :name, presence: true
  validates :email, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, inclusion: { in: ROLES }
  validates :password, length: { minimum: 8 }, allow_nil: true

  def staff?
    role == "staff"
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase if email.present?
  end
end
