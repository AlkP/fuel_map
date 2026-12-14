class CreateFuelPrices < ActiveRecord::Migration[8.1]
  def change
    create_table :fuel_prices do |t|
      t.references :station, null: false, foreign_key: true
      t.references :fuel_type, null: false, foreign_key: true
      t.decimal :cost, precision: 8, scale: 2, null: false

      t.timestamps
    end

    add_index :fuel_prices, [ :station_id, :fuel_type_id ]
  end
end
