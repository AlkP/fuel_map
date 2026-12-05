class FuelPriceSaverService
  def self.call(...)
    new(...).call
  end

  def initialize(stations_data)
    @stations_data = stations_data
  end

  def call
    return unless @stations_data.is_a?(Array)

    @stations_data.each do |data|
      save_prices(data)
    end
  end

  private

  def save_prices(data)
    azs_id = data["azsId"]
    station = Station.find_by(azs_id: azs_id)

    return unless station
    return unless data["fuels"].is_a?(Array)

    data["fuels"].each do |fuel_data|
      next unless available_for_sale?(fuel_data)

      create_price(station, fuel_data)
    end
  rescue => e
    Rails.logger.error "[FuelPriceSaverService] Ошибка для АЗС #{azs_id}: #{e.message}"
  end

  def available_for_sale?(fuel_data)
    fuel_data["payByCash"] || fuel_data["payByCard"] || fuel_data["payByTalon"]
  end

  def create_price(station, fuel_data)
    code = fuel_data["type"]

    fuel_type = FuelType.find_or_create_by!(code: code) do |ft|
      ft.name = fuel_data["name"]
    end

    station.fuel_prices.create!(
      fuel_type: fuel_type,
      cost: fuel_data["cost"]
    )
  end
end
