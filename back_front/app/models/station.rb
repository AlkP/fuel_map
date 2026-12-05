class Station < ApplicationRecord
  has_many :station_fuel_types, dependent: :destroy
  has_many :fuel_types, through: :station_fuel_types

  has_many :fuel_prices, dependent: :destroy

  validates :azs_id, presence: true, uniqueness: true
end
