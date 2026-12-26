class AddPriceUpdatedAtToFuelPrices < ActiveRecord::Migration[8.1]
  def change
    add_column :fuel_prices, :price_updated_at, :datetime
  end
end
