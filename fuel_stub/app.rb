# frozen_string_literal: true

require 'sinatra/base'
require 'json'
require 'erb'

class FuelService < Sinatra::Base
  FUEL_TYPES = %w[ai92 ai95 dt].freeze

  BASE_URL = ENV.fetch('BASE_URL', 'https://example.com')

  TARGET_URL  = "#{BASE_URL}/?fuelTypes=#{ERB::Util.url_encode(FUEL_TYPES.to_json)}".freeze
  API_URL     = "#{BASE_URL}/api/public/map".freeze
  AZS_API_URL = "#{BASE_URL}/api/public/azs".freeze

  FIXTURES_DIR = File.expand_path('fixtures', __dir__)

  configure do
    set :bind, ENV.fetch('BIND', '0.0.0.0')
    set :port, ENV.fetch('PORT', 4567).to_i
    set :show_exceptions, false
    set :raise_errors,    false
    
    set :host_authorization, { permitted_hosts: [] } 
  end

  helpers do
    def send_fixture(name, content_type:)
      path = File.join(FIXTURES_DIR, name)
      halt 500, { error: "Fixture not found: #{name}" }.to_json unless File.exist?(path)

      content_type content_type
      File.read(path)
    end

    def json_response(data, status: 200)
      status status
      content_type :json
      JSON.pretty_generate(data)
    end
  end

  # TARGET_URL — HTML
  get '/' do
    send_fixture('index.html', content_type: :html)
  end

  # API_URL — JSON
  post '/api/public/map' do
    send_fixture('map.json', content_type: :json)
  end

  # AZS_API_URL — JSON
  get '/api/public/azs' do
    send_fixture('azs.json', content_type: :json)
  end

  # AZS_API_URL: Конкретная АЗС по ID
  get '/api/public/azs/:id' do
    id = params[:id]
    filename = "#{id}.json"
    path = File.join(FIXTURES_DIR, filename)

    if File.exist?(path)
      content_type :json
      File.read(path)
    else
      # Если файла нет — возвращаем 404 и null (nil в JSON)
      status 404
      content_type :json
      JSON.pretty_generate(nil)
    end
  end

  not_found do
    json_response({ error: 'Not found', path: request.path_info }, status: 404)
  end

  error do
    json_response(
      { error: 'Internal server error', message: env['sinatra.error']&.message },
      status: 500
    )
  end

  run! if app_file == $PROGRAM_NAME
end
