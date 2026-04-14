module Api
  module V1
    class PricesController < ApplicationController
      skip_before_action :verify_authenticity_token, raise: false

      def show
        symbol = params[:symbol].downcase
        price = CryptoPriceCache.fetch(symbol)
        if price
          render json: { symbol: symbol, price_usd: price, retrieved_at: Time.current }
        else
          render json: { error: "Price unavailable for '#{symbol}'" }, status: :service_unavailable
        end
      end
    end
  end
end
