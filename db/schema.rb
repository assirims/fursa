# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_02_09_170000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", limit: 255, null: false
    t.string "name", limit: 100
    t.string "password_digest", limit: 128, null: false
    t.string "provider", limit: 50
    t.string "reset_password_digest", limit: 64
    t.datetime "reset_password_sent_at"
    t.string "uid", limit: 255
    t.datetime "updated_at", null: false
    t.string "username", limit: 50, null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["provider", "uid"], name: "index_users_on_provider_and_uid", unique: true, where: "((provider IS NOT NULL) AND (uid IS NOT NULL))"
    t.index ["reset_password_digest"], name: "index_users_on_reset_password_digest", where: "(reset_password_digest IS NOT NULL)"
    t.index ["username"], name: "index_users_on_username", unique: true
  end
end
