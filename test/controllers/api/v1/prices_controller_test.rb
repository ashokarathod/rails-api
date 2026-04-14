require "test_helper"

class Api::V1::PricesControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    CryptoPriceCache.write("bitcoin", 50000)
    
    get api_v1_crypto_price_url(symbol: "bitcoin")
    assert_response :success
    
    json_response = JSON.parse(response.body)
    assert_equal "bitcoin", json_response["symbol"]
    assert_equal 50000, json_response["price_usd"]
  end

  test "should return error if price unavailable" do
    # Ensure cache miss and API failure
    CryptoPriceCache.stubs(:fetch).returns(nil)
    
    get api_v1_crypto_price_url(symbol: "nonexistent")
    assert_response :service_unavailable
    
    json_response = JSON.parse(response.body)
    assert_match /Price unavailable/, json_response["error"]
  end
end
