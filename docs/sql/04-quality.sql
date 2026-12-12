-- Stored records and latest source timestamp; age alone is not a market-aware alert.
SELECT ticker, COUNT(*) AS records, MIN(date) AS first_date, MAX(date) AS last_date,
       MAX(ingested_at) AS last_ingestion
FROM kafka_market.daily_prices GROUP BY ticker;
SELECT ticker, COUNT(*) AS records, MIN(timestamp) AS first_bar, MAX(timestamp) AS last_bar,
       MAX(ingested_at) AS last_ingestion
FROM kafka_market.minute_prices GROUP BY ticker;
-- OHLC checks for both intervals.
SELECT 'daily' AS dataset, COUNT(*) AS invalid FROM kafka_market.daily_prices
WHERE LEAST(open,high,low,close) <= 0 OR low > LEAST(open,close) OR high < GREATEST(open,close) OR low > high
UNION ALL
SELECT 'minute', COUNT(*) FROM kafka_market.minute_prices
WHERE LEAST(open,high,low,close) <= 0 OR low > LEAST(open,close) OR high < GREATEST(open,close) OR low > high;
-- Duplicate check (normally prevented by primary key).
SELECT timestamp,ticker,COUNT(*) FROM kafka_market.minute_prices GROUP BY timestamp,ticker HAVING COUNT(*) > 1;
-- Historical ingestion delay includes backfill and revision time; not feed latency.
SELECT DISTINCT ON (ticker) ticker,timestamp,ingested_at,
       EXTRACT(EPOCH FROM (ingested_at-timestamp))/60 AS delay_minutes
FROM kafka_market.minute_prices ORDER BY ticker,timestamp DESC;
