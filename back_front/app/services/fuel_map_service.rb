class FuelMapService
  include Dry::Transaction

  CACHE_TTL = 25.minutes
  BATCH_SIZE = 15
  PAUSE_BETWEEN_BATCHES = 12
  ACTIVE_STATIONS_TTL = 30.minutes
  ACTIVE_STATIONS_CACHE_KEY = "fuel_map/active_stations"
  RENDER_DATA_CACHE_KEY = "fuel_map/render_data"

  BASE_URL = ENV.fetch("TOPLIVO_BASE_URL", "http://localhost:3001")

  FUEL_TYPES = %w[ai92 ai95 dt].freeze
  TARGET_URL = "#{BASE_URL}/?fuelTypes=#{ERB::Util.url_encode(FUEL_TYPES.to_json)}".freeze
  API_URL = "#{BASE_URL}/api/public/map".freeze
  AZS_API_URL = "#{BASE_URL}/api/public/azs".freeze

  step :init_browser
  step :navigate_and_check
  step :fetch_data
  step :fetch_details
  step :update_active_stations_cache
  step :cache_map_data

  def self.call(...)
    new.call(...)
  end

  private

  def init_browser(_input)
    browser = Ferrum::Browser.new(
      headless: true,
      process_timeout: 30,
      browser_options: {
        "no-sandbox" => nil,            # Обязательно для многих серверов/Docker
        "disable-dev-shm-usage" => nil, # Помогает, если мало памяти
        "user-agent" => "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
      }
    )

    Success(browser: browser)
  rescue Ferrum::ProcessTimeoutError => e
    Rails.logger.error "[FuelMapService] Ошибка запуска Chrome: #{e.message}"
    Rails.logger.debug "[FuelMapService] Вывод Chrome:\n#{e.output}"
    Failure[:browser_start_failed, e.message]
  end

  def navigate_and_check(browser:)
    page = browser.create_page
    page.go_to(TARGET_URL)
    sleep 3

    wait_for_protection(page)
    sleep 3

    Rails.logger.info "[FuelMapService] Проверка пройдена, получаем данные через API..."
    Success(browser: browser, page: page)
  rescue => e
    # Если тут ошибка, нужно закрыть браузер вручную, так как следующий шаг не сработает
    Rails.logger.error "[FuelMapService] Ошибка навигации: #{e.message}"
    browser.quit if defined?(browser) && browser
    Failure[:navigation_failed, e.message]
  end

  def fetch_data(browser:, page:)
    response_body = request_fuel_map(page)
    parsed_data = JSON.parse(response_body)

    stations = parsed_data["payload"] || []

    cookies_string = format_cookies(page)

    Success(stations: stations, cookies: cookies_string)
  rescue => e
    Rails.logger.error "[FuelMapService] Ошибка при запросе к API: #{e.message}"
    Failure[:api_request_failed, e.message]
  ensure
    browser&.quit
  end

  def fetch_details(stations:, cookies:)
    enriched_stations = []

    stations.each_slice(BATCH_SIZE).with_index do |batch, index|
      Rails.logger.info "[FuelMapService] Обработка партии #{index + 1} (запросов: #{batch.size})"
      enriched_stations.concat(fetch_batch(batch, cookies))
      pause_if_needed(index, stations.size)
    end

    enriched_stations.compact!

    Success(enriched_stations: enriched_stations)
  rescue => e
    Rails.logger.error "[FuelMapService] Ошибка при обогащении данных: #{e.message}"
    Failure[:details_failed, e.message]
  end

  def cache_map_data(enriched_stations:)
    Rails.logger.info "[FuelMapService] Формирование и кэширование данных для карты..."

    render_data = enriched_stations.map do |s|
      # available_fuels = (s["fuels"] || []).select { _1["payByCash"] || _1["payByCard"] || _1["payByTalon"] }
      available_fuels = (s["fuels"] || []).select { _1["payByCash"] || _1["payByCard"] }

      {
        id: s["azsId"],
        name: s["name"],
        address: s["address"],
        lat: s.dig("location", "lat"),
        lon: s.dig("location", "lon"),
        price_updated_at: s["priceUpdatedAt"],
        fuel_types: available_fuels.map { |f| f["type"] }.uniq
      }
    end

    Rails.cache.write(RENDER_DATA_CACHE_KEY, render_data, expires_in: ACTIVE_STATIONS_TTL)

    Success(enriched_stations)
  rescue => e
    Rails.logger.error "[FuelMapService] Ошибка при кэшировании данных карты: #{e.message}"
    Failure[:map_cache_failed, e.message]
  end

  def update_active_stations_cache(enriched_stations:)
    if enriched_stations.empty?
      return Success(enriched_stations: enriched_stations)
    end

    active_ids = enriched_stations.map { |s| s["azsId"] }
    old_ids = Rails.cache.read(ACTIVE_STATIONS_CACHE_KEY) || []

    Rails.cache.write(ACTIVE_STATIONS_CACHE_KEY, active_ids, expires_in: ACTIVE_STATIONS_TTL)

    if old_ids.sort != active_ids.sort
      Rails.logger.info "[FuelMapService] Список активных АЗС изменился! Отправляем сигнал."
      ActionCable.server.broadcast("fuel_map_channel", { action: "stations_updated" })
    end

    Success(enriched_stations: enriched_stations)
  rescue => e
    Rails.logger.error "[FuelMapService] Ошибка при обновлении кэша активных АЗС: #{e.message}"
    Failure[:active_cache_failed, e.message]
  end

  def fetch_batch(batch, cookies)
    batch.map do |station|
      Concurrent::Promises.future(station) do |st|
        fetch_single_station(st["azsId"], cookies, st["location"])
      end
    end.map(&:value) # Ждем завершения потоков в текущей партии
  end

  def pause_if_needed(index, total_stations)
    return unless (index + 1) * BATCH_SIZE < total_stations

    Rails.logger.info "[FuelMapService] Пауза #{PAUSE_BETWEEN_BATCHES} секунд перед следующей партией..."
    sleep PAUSE_BETWEEN_BATCHES
  end

  def fuel_map_payload
    {
      byCard: true,
      byCash: true,
      byTalon: false,
      fuelTypes: FUEL_TYPES,
      traders: []
    }
  end

  def format_cookies(page)
    page.cookies.map { |cookie| "#{cookie.name}=#{cookie.value}" }.join("; ")
  end

  def request_fuel_map(page)
    uri = URI(API_URL)

    request = Net::HTTP::Post.new(uri)
    request["Content-Type"] = "application/json"
    request["Cookie"] = format_cookies(page)
    request.body = fuel_map_payload.to_json

    Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
      http.request(request).body
    end
  end

  def wait_for_protection(page)
    unless page.html.include?("Проверка завершится")
      Rails.logger.info "[FuelMapService] Проверки нет (возможно, использованы куки). Идем дальше."
      return
    end

    Rails.logger.info "[FuelMapService] Обнаружена проверка, ждем..."

    begin
      page.wait_until!(timeout: 20) do
        page.html.include?("Данные о наличии топлива")
      end
      Rails.logger.info "[FuelMapService] Проверка успешно пройдена."
    rescue Ferrum::TimeoutError
      Rails.logger.warn "[FuelMapService] Таймаут проверки. Возможно, что-то пошло не так."
      log_timeout(page)
    end
  end

  def log_timeout(page)
    timestamp = Time.current.strftime("%Y-%m-%d_%H-%M-%S")
    filename = "screenshot_timeout_error_#{timestamp}.png"
    filepath = Rails.root.join("tmp", filename).to_s

    page.screenshot(path: filepath)

    Rails.logger.warn "[FuelMapService] Скриншот таймаута сохранен: #{filepath}"
    Rails.logger.warn "[FuelMapService] Текущий URL: #{page.url}"
  end

  # Конструкция Rails.cache.fetch(..., skip_nil: true) может вести себя неочевидно
  # поменял длинный код из ада, но вроде теперь должно работать стабильно
  # def fetch_single_station(azs_id, cookies, fallback_location)
  #   Rails.cache.fetch(cache_key_for(azs_id), expires_in: CACHE_TTL, skip_nil: true) do
  #     fetch_single_station_uncached(azs_id, cookies, fallback_location)
  #   end
  # end

  def fetch_single_station(azs_id, cookies, fallback_location)
    cache_key = cache_key_for(azs_id)

    # 1. Пробуем взять из кеша
    cached = Rails.cache.read(cache_key)
    if cached.present?
      Rails.logger.info "[FuelMapService] ✅ Взято из кеша: #{azs_id}"
      return cached
    end

    # 2. Идем в сеть
    Rails.logger.info "[FuelMapService] ⏳ В кеше нет, идем в сеть: #{azs_id}"
    result = fetch_single_station_uncached(azs_id, cookies, fallback_location)

    # 3. Сохраняем только валидные данные
    if result.present?
      Rails.cache.write(cache_key, result, expires_in: CACHE_TTL)
      Rails.logger.info "[FuelMapService] 💾 Сохранено в кеш: #{azs_id}"
    else
      Rails.logger.warn "[FuelMapService] ❌ Пустой ответ, в кеш не пишем: #{azs_id}"
    end

    result
  end

  def cache_key_for(azs_id)
    "fuel_map/azs/#{azs_id}"
  end

  def fetch_single_station_uncached(azs_id, cookies, fallback_location)
    Rails.logger.info "[FuelMapService] Запрос данных для АЗС: #{azs_id}"
    response_body = get_station_data(azs_id, cookies)
    return nil if response_body.blank?

    data = JSON.parse(response_body)
    return nil unless data.is_a?(Hash) && data["status"] == "ok"
    return nil unless data["payload"].is_a?(Hash) && data["payload"].present?

    result = map_station_payload(data["payload"], fallback_location)
    return nil unless result["azsId"].present?

    result
  rescue => e
    Rails.logger.warn "[FuelMapService] Ошибка при запросе к АЗС #{azs_id}: #{e.message}"
    nil
  end

  def get_station_data(azs_id, cookies)
    uri = URI("#{AZS_API_URL}/#{azs_id}")

    request = Net::HTTP::Get.new(uri)
    request["Accept"] = "application/json"
    request["Cookie"] = cookies

    Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") do |http|
      http.request(request).body
    end
  rescue => e
    Rails.logger.warn "[FuelMapService] Сетевая ошибка при запросе к АЗС #{azs_id}: #{e.message}"
    nil
  end

  def map_station_payload(payload, fallback_location)
    {
      "azsId" => payload["id"],
      "location" => payload["location"] || fallback_location,
      "name" => payload["name"],
      "address" => payload["address"],
      "priceUpdatedAt" => payload["priceUpdatedAt"],
      "fuels" => payload["fuels"]
    }
  end
end
