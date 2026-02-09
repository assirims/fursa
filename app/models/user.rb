# frozen_string_literal: true

class User < ApplicationRecord
  # BCrypt-backed authentication. Requires the `password_digest` column.
  # Provides: `password=`, `password_confirmation=`, `authenticate`
  has_secure_password

  # --- Validations ---
  validates :username,
    presence: true,
    uniqueness: true,
    length: { maximum: 50 },
    format: {
      with: /\A[a-zA-Z0-9_]+\z/,
      message: "can only contain letters, numbers, and underscores"
    }

  validates :email,
    presence: true,
    uniqueness: { case_sensitive: false },
    length: { maximum: 255 },
    format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :name, length: { maximum: 100 }, allow_nil: true

  # Normalize email to lowercase before saving for consistent lookups.
  normalizes :email, with: ->(email) { email.strip.downcase }
end
