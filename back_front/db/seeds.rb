# db/seeds.rb

fuel_types = [
  { code: "ai92",    name: "АИ-92" },
  { code: "ai92p",   name: "АИ-92+" },
  { code: "ai95",    name: "АИ-95" },
  { code: "ai95p",   name: "АИ-95+" },
  { code: "ai100",   name: "АИ-100" },
  { code: "dt",      name: "ДТ" },
  { code: "dtp",     name: "ДТ+" },
  { code: "propane", name: "Пропан" },
  { code: "methane", name: "Метан" }
]

fuel_types.each do |ft|
  # find_or_create_by! безопасно для повторного запуска (идемпотентность)
  FuelType.find_or_create_by!(code: ft[:code]) do |f|
    f.name = ft[:name]
  end
end

puts "✅ Справочник топлива успешно обновлен. Всего типов: #{FuelType.count}"
