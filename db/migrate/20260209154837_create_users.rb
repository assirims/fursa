# frozen_string_literal: true

# Migration: CreateUsers
#
# Creates the `users` table with authentication-ready fields.
#
# Schema design decisions:
#   - `username` and `email` are both required and unique, with dedicated indexes
#     for fast lookups during authentication and profile resolution.
#   - `password_digest` stores the output of BCrypt (or Argon2). BCrypt hashes are
#     up to 60 characters, but we use a generous limit of 128 characters to
#     accommodate future algorithm upgrades (e.g., Argon2id hashes can be longer).
#     Rails' `has_secure_password` writes to this column automatically.
#   - `name` is nullable because it is optional profile data, not required for auth.
#   - `created_at` and `updated_at` are handled by `t.timestamps` which sets
#     `null: false` and a `DEFAULT CURRENT_TIMESTAMP` precision of 6 (microseconds)
#     on PostgreSQL. ActiveRecord manages `updated_at` on every save.
#
class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      # --- Authentication fields ---

      # Username: required, unique, indexed for fast lookups.
      # Varchar(50) keeps usernames reasonably short for display and URL usage.
      t.string :username, null: false, limit: 50

      # Email: required, unique, indexed for login and account recovery.
      # Varchar(255) follows RFC 5321 maximum length for email addresses.
      t.string :email, null: false, limit: 255

      # Password digest: stores the hashed password produced by BCrypt/Argon2.
      #
      # Why 128 characters?
      #   - BCrypt hashes are exactly 60 characters ($2a$12$...).
      #   - Argon2id hashes can reach ~97 characters ($argon2id$v=19$m=...).
      #   - 128 provides headroom for future algorithm changes without requiring
      #     another migration. This column should NEVER store plaintext passwords.
      #
      # Rails' `has_secure_password` expects this column to be named `password_digest`.
      t.string :password_digest, null: false, limit: 128

      # --- Profile fields ---

      # Display name: optional, nullable. Kept separate from username so users
      # can have a human-readable name without affecting their unique identifier.
      t.string :name, limit: 100

      # --- Timestamps ---
      # Adds `created_at` and `updated_at` columns (both NOT NULL, precision: 6).
      # PostgreSQL will default `created_at` to CURRENT_TIMESTAMP.
      # ActiveRecord automatically updates `updated_at` on every record save.
      t.timestamps
    end

    # Unique index on username — enforces uniqueness at the database level
    # (in addition to the model validation) and speeds up lookups.
    add_index :users, :username, unique: true

    # Unique index on email — same rationale as username.
    # Using `lower(email)` via a functional index would be ideal for
    # case-insensitive lookups, but Rails' `uniqueness` validation with
    # `case_sensitive: false` + a standard unique index is sufficient here.
    add_index :users, :email, unique: true
  end
end
