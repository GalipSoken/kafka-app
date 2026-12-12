-- Saklanan kayıtlar ve son kaynak zamanı; veri yaşı tek başına piyasa takvimine duyarlı bir uyarı değildir.
SELECT ticker, COUNT(*) AS records, MIN(date) AS first_date, MAX(date) AS last_date,
       MAX(ingested_at) AS last_ingestion
FROM kafka_market.daily_prices GROUP BY ticker;
SELECT ticker, COUNT(*) AS records, MIN(timestamp) AS first_bar, MAX(timestamp) AS last_bar,
       MAX(ingested_at) AS last_ingestion
FROM kafka_market.minute_prices GROUP BY ticker;
-- Her iki periyot için OHLC kontrolleri.
SELECT 'daily' AS dataset, COUNT(*) AS invalid FROM kafka_market.daily_prices
WHERE LEAST(open,high,low,close) <= 0 OR low > LEAST(open,close) OR high < GREATEST(open,close) OR low > high
UNION ALL
SELECT 'minute', COUNT(*) FROM kafka_market.minute_prices
WHERE LEAST(open,high,low,close) <= 0 OR low > LEAST(open,close) OR high < GREATEST(open,close) OR low > high;
-- Tekrarlı kayıt kontrolü (normalde birincil anahtar engeller).
SELECT timestamp,ticker,COUNT(*) FROM kafka_market.minute_prices GROUP BY timestamp,ticker HAVING COUNT(*) > 1;
-- Tarihsel yükleme gecikmesi geçmiş veri yükleme ve düzeltme süresini içerir; kaynak akış gecikmesi değildir.
SELECT DISTINCT ON (ticker) ticker,timestamp,ingested_at,
       EXTRACT(EPOCH FROM (ingested_at-timestamp))/60 AS delay_minutes
FROM kafka_market.minute_prices ORDER BY ticker,timestamp DESC;
