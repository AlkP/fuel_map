Rails.application.routes.draw do
  mount ActionCable.server => "/cable"

  root 'stations#map'

  get "up" => "rails/health#show", as: :rails_health_check
  get '/map', to: 'stations#map'
end
