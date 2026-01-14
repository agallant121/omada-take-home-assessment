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

ActiveRecord::Schema[8.0].define(version: 2026_01_14_143855) do
  create_table "accounts", force: :cascade do |t|
    t.string "business_name", null: false
    t.text "business_address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "billing_frequencies", force: :cascade do |t|
    t.string "name", null: false
    t.integer "period", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_billing_frequencies_on_name", unique: true
  end

  create_table "invoices", force: :cascade do |t|
    t.integer "subscription_id", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.string "status", null: false
    t.date "due_date", null: false
    t.date "paid_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.date "billing_start_date"
    t.date "billing_end_date"
    t.string "description"
    t.index ["status"], name: "index_invoices_on_status"
    t.index ["subscription_id"], name: "index_invoices_on_subscription_id"
  end

  create_table "plans", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.text "features"
    t.decimal "base_price", precision: 10, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "widget_limit", default: 0, null: false
    t.index ["name"], name: "index_plans_on_name", unique: true
  end

  create_table "subscriptions", force: :cascade do |t|
    t.integer "plan_id", null: false
    t.integer "billing_frequency_id", null: false
    t.string "status", null: false
    t.date "start_date", null: false
    t.date "end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "account_id", null: false
    t.index ["account_id"], name: "index_subscriptions_on_account_id"
    t.index ["billing_frequency_id"], name: "index_subscriptions_on_billing_frequency_id"
    t.index ["plan_id"], name: "index_subscriptions_on_plan_id"
    t.index ["status"], name: "index_subscriptions_on_status"
  end

  add_foreign_key "invoices", "subscriptions"
  add_foreign_key "subscriptions", "accounts"
  add_foreign_key "subscriptions", "billing_frequencies"
  add_foreign_key "subscriptions", "plans"
end
