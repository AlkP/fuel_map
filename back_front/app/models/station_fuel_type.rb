class StationFuelType < ApplicationRecord
  belongs_to :station
  belongs_to :fuel_type

  validates :fuel_type_id, uniqueness: { scope: :station_id }
end
