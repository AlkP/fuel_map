class StationsController < ApplicationController
  def map
    cached_ids = FuelMapService.cached_active_station_ids

    stations_scope = Station.includes(:fuel_prices)
    stations_scope = stations_scope.where(azs_id: cached_ids) if cached_ids.any?

    @stations = stations_scope.all.map do |station|
      available_fuel_types = station.fuel_prices
                                    .order(created_at: :desc)
                                    .map { |fp| fp.fuel_type.code }
                                    .uniq

      {
        id: station.azs_id,
        name: station.name,
        address: station.address,
        lat: station.location["lat"],
        lon: station.location["lon"],
        fuel_types: available_fuel_types
      }
    end

    @all_fuel_types = FuelType.all
  end
end
