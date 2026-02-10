# frozen_string_literal: true

class User < ApplicationRecord
  # BCrypt-backed authentication. Requires the `password_digest` column.
  # OAuth users get a random password they never use.
  has_secure_password validations: false

  USERNAME_FORMAT = /\A[a-zA-Z0-9_]+\z/

  # --- Validations ---
  validates :username,
    presence: true,
    uniqueness: true,
    length: { maximum: 50 },
    format: {
      with: USERNAME_FORMAT,
      message: "can only contain letters, numbers, and underscores"
    }

  def self.valid_username_format?(value)
    value.present? && value.match?(USERNAME_FORMAT)
  end

  validates :email,
    presence: true,
    uniqueness: { case_sensitive: false },
    length: { maximum: 255 },
    format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :password, presence: true, on: :create, if: -> { provider.blank? }
  validates :password, length: { minimum: 6 }, allow_blank: true

  validates :name, length: { maximum: 100 }, allow_nil: true

  # Normalize before saving for consistent lookups.
  normalizes :email, with: ->(email) { email.strip.downcase }
  normalizes :username, with: ->(u) { u.to_s.strip.downcase }

  # --- OAuth ---

  scope :oauth, -> { where.not(provider: nil) }

  def oauth_user?
    provider.present?
  end

  # --- Password reset ---

  def reset_password_expired?
    PasswordResetService.reset_expired?(self)
  end
end
