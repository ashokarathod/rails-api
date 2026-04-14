class FetchCryptoPriceJob < ApplicationJob
  queue_as :default
  SYMBOLS = %w[bitcoin ethereum solana].freeze

  def perform
    SYMBOLS.each do |symbol|
      price = CoinGeckoService.fetch_price(symbol)
      if price
        CryptoPriceCache.write(symbol, price)
        Rails.logger.info("[FetchCryptoPriceJob] Updated #{symbol}: $#{price}")
      else
        # Fallback: Last known price remains in cache if API fails
        Rails.logger.warn("[FetchCryptoPriceJob] API failed for #{symbol}, keeping old price.")
      end
    end
  
    # Self-scheduling loop (runs every 60 seconds)
    FetchCryptoPriceJob.set(wait: 1.minute).perform_later
  end
end
