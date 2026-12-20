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

ActiveRecord::Schema[8.1].define(version: 2026_12_20_133200) do
  create_table "claims", force: :cascade do |t|
    t.integer "item_id", null: false
    t.integer "claimant_id", null: false
    t.text "message", null: false
    t.string "status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["claimant_id"], name: "index_claims_on_claimant_id"
    t.index ["created_at", "id"], name: "index_claims_on_created_at_and_id"
    t.index ["item_id", "claimant_id"], name: "index_claims_on_item_id_and_claimant_id", unique: true
    t.index ["item_id"], name: "index_claims_on_item_id"
    t.index ["status"], name: "index_claims_on_status"
    t.check_constraint "status IN ('pending', 'approved', 'rejected')", name: "claims_status_check"
  end

  create_table "items", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "title", null: false
    t.text "description", null: false
    t.string "kind", default: "lost", null: false
    t.string "category", null: false
    t.string "location", null: false
    t.date "occurred_on", null: false
    t.string "status", default: "open", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["category"], name: "index_items_on_category"
    t.index ["created_at", "id"], name: "index_items_on_created_at_and_id"
    t.index ["kind", "status"], name: "index_items_on_kind_and_status"
    t.index ["status"], name: "index_items_on_status"
    t.index ["user_id"], name: "index_items_on_user_id"
    t.check_constraint "kind IN ('lost', 'found')", name: "items_kind_check"
    t.check_constraint "status IN ('open', 'claimed', 'resolved')", name: "items_status_check"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email", null: false
    t.string "role", default: "student", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "password_digest", null: false
    t.index "lower(trim(email))", name: "index_users_on_normalized_email", unique: true
    t.check_constraint "role IN ('student', 'staff')", name: "users_role_check"
  end

  add_foreign_key "claims", "items", on_delete: :cascade
  add_foreign_key "claims", "users", column: "claimant_id", on_delete: :cascade
  add_foreign_key "items", "users", on_delete: :cascade
end
