require "test_helper"

class CryptoPriceCacheTest < ActiveSupport::TestCase
  test "reads and writes to cache" do
    CryptoPriceCache.write("bitcoin", 50000)
    assert_equal 50000, CryptoPriceCache.read("bitcoin")
  end

  test "fetches from API if cache miss" do
    CoinGeckoService.expects(:fetch_price).with("bitcoin").returns(60000)
    # Ensure cache is empty
    Rails.cache.clear
    
    price = CryptoPriceCache.fetch("bitcoin")
    assert_equal 60000, price
    assert_equal 60000, CryptoPriceCache.read("bitcoin")
  end
end
