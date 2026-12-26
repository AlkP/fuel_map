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

ActiveRecord::Schema[8.1].define(version: 2026_12_26_040528) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "fuel_prices", force: :cascade do |t|
    t.bigint "station_id", null: false
    t.bigint "fuel_type_id", null: false
    t.decimal "cost", precision: 8, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "price_updated_at"
    t.boolean "active", default: true
    t.index ["active"], name: "index_fuel_prices_on_active"
    t.index ["fuel_type_id"], name: "index_fuel_prices_on_fuel_type_id"
    t.index ["station_id", "fuel_type_id"], name: "index_fuel_prices_on_station_id_and_fuel_type_id"
    t.index ["station_id"], name: "index_fuel_prices_on_station_id"
  end

  create_table "fuel_types", force: :cascade do |t|
    t.string "code"
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_fuel_types_on_code", unique: true
  end

  create_table "fuels", force: :cascade do |t|
    t.bigint "station_id", null: false
    t.string "fuel_type"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["station_id"], name: "index_fuels_on_station_id"
  end

  create_table "station_fuel_types", force: :cascade do |t|
    t.bigint "station_id", null: false
    t.bigint "fuel_type_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["fuel_type_id"], name: "index_station_fuel_types_on_fuel_type_id"
    t.index ["station_id", "fuel_type_id"], name: "index_station_fuel_types_on_station_id_and_fuel_type_id", unique: true
    t.index ["station_id"], name: "index_station_fuel_types_on_station_id"
  end

  create_table "stations", force: :cascade do |t|
    t.string "azs_id"
    t.jsonb "location"
    t.string "name"
    t.string "address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["azs_id"], name: "index_stations_on_azs_id", unique: true
  end

  add_foreign_key "fuel_prices", "fuel_types"
  add_foreign_key "fuel_prices", "stations"
  add_foreign_key "fuels", "stations"
  add_foreign_key "station_fuel_types", "fuel_types"
  add_foreign_key "station_fuel_types", "stations"
end
