class Fuel < ApplicationRecord
  belongs_to :station
  belongs_to :fuel_type, optional: true
end
