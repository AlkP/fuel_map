class StationSaverService
  def self.call(...)
    new(...).call
  end

  def initialize(stations_data)
    @stations_data = stations_data
  end

  def call
    return unless @stations_data.is_a?(Array)

    @stations_data.each do |data|
      save_station(data)
    end
  end

  private

  def save_station(data)
    azs_id = data["azsId"]
    # Rails.logger.info "[StationSaverService] Данные: #{data.inspect}, azs_id: #{azs_id.inspect}"

    return if azs_id.blank?
    return if Station.exists?(azs_id: azs_id)

    station = Station.create!(
      azs_id: azs_id,
      location: data["location"],
      name: data["name"],
      address: data["address"]
    )

    process_fuels(station, data["fuels"]) if data["fuels"].is_a?(Array)
  rescue => e
    Rails.logger.error "[StationSaverService] Ошибка при сохранении АЗС #{azs_id}: #{e.message}"
  end

  def process_fuels(station, fuels_data)
    codes = fuels_data.map { |f| f["type"] }.compact.uniq

    codes.each do |code|
      fuel_type = FuelType.find_or_create_by!(code: code) do |ft|
        ft.name = code
      end

      StationFuelType.find_or_create_by!(
        station: station,
        fuel_type: fuel_type
      )
    end
  end
end
