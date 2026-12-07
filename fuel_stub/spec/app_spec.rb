# frozen_string_literal: true

require 'spec_helper'

RSpec.describe FuelService do
  describe 'GET /' do
    it 'returns the index.html fixture' do
      get '/'
      expect(last_response).to be_ok
      expect(last_response.content_type).to eq('text/html;charset=utf-8')
      expect(last_response.body).to include('<!DOCTYPE html>') # Assuming index.html has this
    end
  end

  describe 'POST /api/public/map' do
    it 'returns the map.json fixture' do
      post '/api/public/map'
      expect(last_response).to be_ok
      expect(last_response.content_type).to eq('application/json')
      
      json = JSON.parse(last_response.body)
      expect(json).to be_a(Hash)
    end
  end

  describe 'GET /api/public/azs' do
    it 'returns the azs.json fixture' do
      get '/api/public/azs'
      expect(last_response).to be_ok
      expect(last_response.content_type).to eq('application/json')
      
      json = JSON.parse(last_response.body)
      expect(json['items']).to be_an(Array)
    end
  end

  describe 'GET /api/public/azs/:id' do
    context 'when fixture exists' do
      let(:id) { '0afae48b-279f-4ece-b19e-64608fbb286a' }
      
      it 'returns the specific azs fixture' do
        get "/api/public/azs/#{id}"
        expect(last_response).to be_ok
        expect(last_response.content_type).to eq('application/json')
        
        json = JSON.parse(last_response.body)
        expect(json['payload']['id']).to eq(id)
      end
    end

    context 'when fixture does not exist' do
      it 'returns 404 with the custom not_found JSON' do
        get '/api/public/azs/non-existent-id'
        expect(last_response.status).to eq(404)
        expect(last_response.content_type).to eq('application/json')
        
        json = JSON.parse(last_response.body)
        expect(json['error']).to eq('Not found')
      end
    end
  end

  describe 'Error handling' do
    it 'returns a JSON error for unknown routes' do
      get '/unknown/route'
      expect(last_response.status).to eq(404)
      expect(last_response.content_type).to eq('application/json')
      
      json = JSON.parse(last_response.body)
      expect(json['error']).to eq('Not found')
    end

    it 'returns a JSON error for internal server errors' do
      # Force an error by calling a route that might fail or mock a failure
      # Since we don't have a direct "error" route, we can simulate one if needed
      # but let's test if we can trigger the 'halt 500' in send_fixture
      allow_any_instance_of(FuelService).to receive(:send_fixture).and_raise("Test Error")
      
      get '/'
      expect(last_response.status).to eq(500)
      expect(last_response.content_type).to eq('application/json')
      
      json = JSON.parse(last_response.body)
      expect(json['error']).to eq('Internal server error')
      expect(json['message']).to eq('Test Error')
    end
  end
end
