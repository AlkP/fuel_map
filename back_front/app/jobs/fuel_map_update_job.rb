class FuelMapUpdateJob < ApplicationJob
  queue_as :default

  def perform
    result = FuelMapService.call

    if result.success?
      stations_data = result.value!
      StationSaverService.call(stations_data)
      FuelPriceSaverService.call(stations_data)
      Rails.logger.info "[FuelMapUpdateJob] Данные успешно обновлены"
    else
      Rails.logger.error "[FuelMapUpdateJob] Ошибка: #{result.failure}"
    end
  end
end
