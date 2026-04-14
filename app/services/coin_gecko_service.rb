class CoinGeckoService
  BASE_URL = "https://api.coingecko.com/api/v3"
  # Replace with environment variable in production
  API_KEY  = ENV.fetch("COINGECKO_API_KEY", "CG-u5ZvsvVpyous4vka8YZcQcAr")

  def self.fetch_price(symbol)
    response = HTTParty.get("#{BASE_URL}/simple/price",
      query: { ids: symbol, vs_currencies: "usd", x_cg_demo_api_key: API_KEY },
      timeout: 5
    )
  
    if response.success?
      response.dig(symbol, "usd")
    else
      Rails.logger.error("[CoinGeckoService] Error: #{response.code}")
      nil
    end
  rescue => e
    Rails.logger.error("[CoinGeckoService] Exception: #{e.message}")
    nil
  end
end
