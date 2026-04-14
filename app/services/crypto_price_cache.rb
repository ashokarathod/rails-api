class CryptoPriceCache
  CACHE_KEY_PREFIX = "crypto_price"
  TTL = 5.minutes

  def self.key(symbol)
    "#{CACHE_KEY_PREFIX}:#{symbol.downcase}"
  end

  def self.write(symbol, price)
    Rails.cache.write(key(symbol), price, expires_in: TTL)
  end

  def self.read(symbol)
    Rails.cache.read(key(symbol))
  end

  def self.fetch(symbol)
    read(symbol) || fetch_from_api_and_cache(symbol)
  end

  private

  def self.fetch_from_api_and_cache(symbol)
    price = CoinGeckoService.fetch_price(symbol)
    write(symbol, price) if price
    price
  end
end
