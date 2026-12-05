class FuelMapChannel < ApplicationCable::Channel
  def subscribed
    stream_from "fuel_map_channel"
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end
end
