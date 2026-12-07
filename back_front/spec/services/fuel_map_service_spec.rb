require 'rails_helper'

RSpec.describe FuelMapService do
  let(:browser) { instance_double(Ferrum::Browser, quit: true) }
  let(:page) { double('Ferrum::Page', go_to: true, cookies: [], html: "Данные о наличии топлива") }

  before do
    allow(Ferrum::Browser).to receive(:new).and_return(browser)
    allow(browser).to receive(:create_page).and_return(page)
    allow(page).to receive(:wait_until!)
  end

  describe '.call' do
    let(:map_api_response) do
      {
        "payload" => [
          { "azsId" => "azs_1", "location" => { "lat" => 45.0, "lon" => 34.0 } }
        ]
      }.to_json
    end

    let(:azs_api_response) do
      {
        "status" => "ok",
        "payload" => {
          "id" => "azs_1",
          "name" => "Тест АЗС",
          "address" => "Тестовая 1",
          "location" => { "lat" => 45.0, "lon" => 34.0 },
          "priceUpdatedAt" => "2026-12-07T12:00:00Z",
          "fuels" => [
            { "type" => "ai95", "name" => "АИ-95", "payByCash" => true }
          ]
        }
      }.to_json
    end

    before do
      allow_any_instance_of(FuelMapService).to receive(:request_fuel_map).and_return(map_api_response)
      allow_any_instance_of(FuelMapService).to receive(:get_station_data).and_return(azs_api_response)
      allow(ActionCable.server).to receive(:broadcast)
    end

    it 'successfully executes the transaction and caches map data' do
      result = described_class.call

      expect(result).to be_success
      value = result.value!
      expect(value).to be_an(Array)
      expect(value.first["azsId"]).to eq("azs_1")

      cached_render_data = Rails.cache.read(FuelMapService::RENDER_DATA_CACHE_KEY)
      expect(cached_render_data).to be_an(Array)
      expect(cached_render_data.first[:id]).to eq("azs_1")
    end
  end
end
