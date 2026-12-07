require 'rails_helper'

RSpec.describe FuelType, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:code) }

    subject { build(:fuel_type) }
    it { should validate_uniqueness_of(:code) }
  end

  describe 'associations' do
    it { should have_many(:station_fuel_types).dependent(:destroy) }
    it { should have_many(:stations).through(:station_fuel_types) }
    it { should have_many(:fuel_prices).dependent(:destroy) }
  end
end
