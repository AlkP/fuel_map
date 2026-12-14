class CreateStationFuelTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :station_fuel_types do |t|
      t.references :station, null: false, foreign_key: true
      t.references :fuel_type, null: false, foreign_key: true

      t.timestamps
    end

    add_index :station_fuel_types, [ :station_id, :fuel_type_id ], unique: true
  end
end
