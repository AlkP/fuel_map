class AddActiveToFuelPrices < ActiveRecord::Migration[8.1]
  def change
    add_column :fuel_prices, :active, :boolean, default: true
    add_index :fuel_prices, :active
  end
end
