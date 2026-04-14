# Crypto Price API Documentation

Welcome to the team! This document explains how the Crypto Price API works, its architecture, and how to maintain it.

## Overview

The Crypto Price API provides real-time (cached) pricing data for cryptocurrencies using the CoinGecko public API.

*   **Endpoint:** `GET /api/v1/prices/:symbol`
*   **Example:** `GET /api/v1/prices/bitcoin`

## Architecture

We use a layered approach to ensure reliability and performance:

1.  **Controller (`Api::V1::PricesController`)**: Handles the HTTP request. It asks the `CryptoPriceCache` for the price.
2.  **Cache Layer (`CryptoPriceCache`)**: Acts as a mediator. It checks Redis for a cached value. If missing, it triggers a fetch through the service.
3.  **Service Layer (`CoinGeckoService`)**: Encapsulates the external API logic. It handles HTTP requests, timeouts, and API keys.
4.  **Background Job (`FetchCryptoPriceJob`)**: A recurring job that runs every 1 minute. It fetches prices for a predefined list of symbols and updates the cache.

## Resiliency & Fallback

*   **Caching**: We cache prices with a 5-minute TTL.
*   **Fallback**: If the CoinGecko API fails during a job run or a request, the system continues to serve the last successfully cached price from Redis.
*   **Job Loop**: The job re-enqueues itself every minute, ensuring the cache stays fresh even if individual runs fail.

## Setup for New Joiners

### 1. Requirements

Ensure you have Redis running:

```bash
redis-server
```

### 2. API Key

The service uses a Demo API key. For production, set the environment variable:

```bash
export COINGECKO_API_KEY='your_key_here'
```

### 3. Starting the Fetcher

Run the provided rake task to kick off the background job loop:

```bash
bundle exec rake crypto:start_price_job
```

### 4. Running Tests

We have high test coverage for the job logic, caching, and the API endpoint:

```bash
bundle exec rails test
```

## Technical Details for Developers

### How the Job Loops

The `FetchCryptoPriceJob` uses `perform_later` in its `perform` method:

```ruby
def perform
  # ... fetch and store ...
  FetchCryptoPriceJob.set(wait: 1.minute).perform_later
end
```

This creates a robust 1-minute interval loop.

### Caching Strategy

We use `Rails.cache` with a Redis backend. The keys are namespaced: `crypto_price:bitcoin`.
