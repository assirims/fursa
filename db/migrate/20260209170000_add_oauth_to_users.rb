# frozen_string_literal: true

class AddOauthToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :provider, :string, limit: 50
    add_column :users, :uid, :string, limit: 255

    add_index :users, %i[provider uid], unique: true, where: "provider IS NOT NULL AND uid IS NOT NULL"
  end
end
