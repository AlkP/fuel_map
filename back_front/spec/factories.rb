FactoryBot.define do
  factory :station do
    sequence(:azs_id) { |n| "azs_#{n}" }
    name { "АЗС Тест" }
    address { "ул. Тестовая, 1" }
    location { [ 44.9521, 34.1024 ] }
  end

  factory :fuel_type do
    sequence(:code) { |n| "ai95_#{n}" }
    name { "АИ-95" }
  end

  factory :fuel_price do
    association :station
    association :fuel_type
    cost { 58.50 }
  end

  factory :station_fuel_type do
    association :station
    association :fuel_type
  end

  factory :fuel do
    association :station
    association :fuel_type
  end
end
