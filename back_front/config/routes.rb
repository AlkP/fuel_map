Rails.application.routes.draw do
  mount ActionCable.server => "/cable"

  # обработка запросов DevTools
  get "/.well-known/appspecific/com.chrome.devtools.json", to: proc { [ 204, {}, [] ] }

  root "stations#map"

  get "up" => "rails/health#show", as: :rails_health_check
  get "/map", to: "stations#map"
end
