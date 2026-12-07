# frozen_string_literal: true

require 'rack/test'
require 'rspec'

ENV['RACK_ENV'] = 'test'

require_relative '../app'

module RSpecMixin
  include Rack::Test::Methods
  def app
    FuelService
  end
end

RSpec.configure do |config|
  config.include RSpecMixin
end
