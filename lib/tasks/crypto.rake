namespace :crypto do
  desc "Start the background job loop for fetching crypto prices"
  task start_price_job: :environment do
    FetchCryptoPriceJob.perform_later
    puts "Start signal sent to background loop."
  end
end
