require 'rails_helper'

RSpec.describe Station, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:azs_id) }
    
    subject { build(:station) }
    it { should validate_uniqueness_of(:azs_id) }
  end

  describe 'associations' do
    it { should have_many(:station_fuel_types).dependent(:destroy) }
    it { should have_many(:fuel_types).through(:station_fuel_types) }
    it { should have_many(:fuel_prices).dependent(:destroy) }
  end
end
