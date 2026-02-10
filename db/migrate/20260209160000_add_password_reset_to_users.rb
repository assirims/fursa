# frozen_string_literal: true

class AddPasswordResetToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :reset_password_digest, :string, limit: 64
    add_column :users, :reset_password_sent_at, :datetime

    add_index :users, :reset_password_digest, where: "reset_password_digest IS NOT NULL"
  end
end
