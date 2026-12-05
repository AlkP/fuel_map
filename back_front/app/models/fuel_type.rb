class FuelType < ApplicationRecord
  has_many :station_fuel_types, dependent: :destroy
  has_many :stations, through: :station_fuel_types

  has_many :fuel_prices, dependent: :destroy

  validates :code, presence: true, uniqueness: true
end
