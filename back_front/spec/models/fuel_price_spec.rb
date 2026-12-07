require 'rails_helper'

RSpec.describe FuelPrice, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:cost) }
    it { should validate_numericality_of(:cost).is_greater_than_or_equal_to(0) }
  end

  describe 'associations' do
    it { should belong_to(:station) }
    it { should belong_to(:fuel_type) }
  end
end
