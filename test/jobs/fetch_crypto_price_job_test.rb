require "test_helper"

class FetchCryptoPriceJobTest < ActiveJob::TestCase
  test "performs fetching and caching" do
    CoinGeckoService.expects(:fetch_price).with("bitcoin").returns(50000)
    CoinGeckoService.expects(:fetch_price).with("ethereum").returns(3000)
    CoinGeckoService.expects(:fetch_price).with("solana").returns(100)

    CryptoPriceCache.expects(:write).with("bitcoin", 50000)
    CryptoPriceCache.expects(:write).with("ethereum", 3000)
    CryptoPriceCache.expects(:write).with("solana", 100)

    FetchCryptoPriceJob.perform_now
  end

  test "schedules next job" do
    FetchCryptoPriceJob.expects(:set).with(wait: 1.minute).returns(FetchCryptoPriceJob)
    FetchCryptoPriceJob.expects(:perform_later)
    
    FetchCryptoPriceJob.perform_now
  end
end
