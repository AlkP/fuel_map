require 'rails_helper'

RSpec.describe StationSaverService do
  describe '#call' do
    let(:stations_data) do
      [
        {
          "azsId" => "123",
          "name" => "Тест АЗС",
          "address" => "Ленина 1",
          "location" => [ 45.0, 34.0 ],
          "fuels" => [
            { "type" => "ai95_unique", "name" => "АИ-95" },
            { "type" => "dt_unique", "name" => "ДТ" }
          ]
        }
      ]
    end

    it 'creates stations, fuel types, and station fuel types correctly' do
      expect {
        described_class.call(stations_data)
      }.to change(Station, :count).by(1)
       .and change(FuelType, :count).by(2)
       .and change(StationFuelType, :count).by(2)

      station = Station.find_by(azs_id: "123")
      expect(station.name).to eq("Тест АЗС")
      expect(station.address).to eq("Ленина 1")
      expect(station.fuel_types.pluck(:code)).to match_array(%w[ai95_unique dt_unique])
    end

    it 'does not duplicate stations on subsequent calls' do
      described_class.call(stations_data)

      expect {
        described_class.call(stations_data)
      }.not_to change(Station, :count)
    end
  end
end
