require 'rails_helper'

RSpec.describe FuelPriceSaverService do
  describe '#call' do
    let!(:station) { create(:station, azs_id: "123") }
    let(:stations_data) do
      [
        {
          "azsId" => "123",
          "fuels" => [
            { "type" => "ai95_fps", "name" => "АИ-95", "cost" => 58.5, "payByCash" => true, "payByCard" => false, "payByTalon" => false },
            { "type" => "ai92_fps", "name" => "АИ-92", "cost" => 54.0, "payByCash" => false, "payByCard" => false, "payByTalon" => false }, # unavailable
            { "type" => "dt_fps", "name" => "ДТ", "cost" => 62.0, "payByCash" => false, "payByCard" => true, "payByTalon" => false }
          ]
        }
      ]
    end

    it 'saves fuel prices only for available fuels' do
      expect {
        described_class.call(stations_data)
      }.to change(FuelPrice, :count).by(2)
       .and change(FuelType, :count).by(2)

      ai95_type = FuelType.find_by(code: "ai95_fps")
      dt_type = FuelType.find_by(code: "dt_fps")

      expect(station.fuel_prices.find_by(fuel_type: ai95_type).cost).to eq(58.5)
      expect(station.fuel_prices.find_by(fuel_type: dt_type).cost).to eq(62.0)
      expect(FuelType.find_by(code: "ai92_fps")).to be_nil
    end
  end
end
