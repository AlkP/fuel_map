class StationsController < ApplicationController
  def map
    @stations = Rails.cache.read(FuelMapService::RENDER_DATA_CACHE_KEY) || []
    @all_fuel_types = FuelType.all
  end
end
