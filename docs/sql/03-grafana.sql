-- Run each query in its own Grafana panel; macros require Grafana.

-- VIX Latest Price (Stat / Table)
SELECT close AS "VIX" FROM kafka_market.minute_prices WHERE ticker = '^VIX' ORDER BY timestamp DESC LIMIT 1;

-- VIX Daily Change (%) (Stat / Table)
WITH prices AS (
    SELECT date, close, LAG(close) OVER (ORDER BY date) AS prev_close
    FROM kafka_market.daily_prices WHERE ticker = '^VIX'
)
SELECT 100.0 * (close / NULLIF(prev_close,0) - 1) AS "VIX Daily Change"
FROM prices ORDER BY date DESC LIMIT 1;

-- VIX Daily Price (Time series)
SELECT date::timestamp AT TIME ZONE 'UTC' AS "time", close AS "VIX"
FROM kafka_market.daily_prices WHERE ticker = '^VIX'
AND $__timeFilter(date::timestamp AT TIME ZONE 'UTC') ORDER BY date;

-- VIX Intraday Price (Time series, Relative time 24h)
SELECT timestamp AS "time", close AS "VIX"
FROM kafka_market.minute_prices WHERE ticker = '^VIX'
AND $__timeFilter(timestamp) ORDER BY timestamp;

-- QQQ Latest Price (Stat / Table)
SELECT close AS "QQQ" FROM kafka_market.minute_prices WHERE ticker = 'QQQ' ORDER BY timestamp DESC LIMIT 1;

-- QQQ Daily Change (%) (Stat / Table)
WITH prices AS (
    SELECT date, close, LAG(close) OVER (ORDER BY date) AS prev_close
    FROM kafka_market.daily_prices WHERE ticker = 'QQQ'
)
SELECT 100.0 * (close / NULLIF(prev_close,0) - 1) AS "QQQ Daily Change"
FROM prices ORDER BY date DESC LIMIT 1;

-- QQQ Daily Price (Time series)
SELECT date::timestamp AT TIME ZONE 'UTC' AS "time", close AS "QQQ"
FROM kafka_market.daily_prices WHERE ticker = 'QQQ'
AND $__timeFilter(date::timestamp AT TIME ZONE 'UTC') ORDER BY date;

-- QQQ Intraday Price (Time series, Relative time 24h)
SELECT timestamp AS "time", close AS "QQQ"
FROM kafka_market.minute_prices WHERE ticker = 'QQQ'
AND $__timeFilter(timestamp) ORDER BY timestamp;

-- Daily Returns (%) (Time series)
WITH returns AS (
    SELECT date, ticker, close, LAG(close) OVER (PARTITION BY ticker ORDER BY date) AS prev_close
    FROM kafka_market.daily_prices WHERE ticker IN ('^VIX','QQQ')
)
SELECT date::timestamp AT TIME ZONE 'UTC' AS "time",
       CASE WHEN ticker = '^VIX' THEN 'VIX' ELSE ticker END AS metric,
       100.0 * (close / NULLIF(prev_close,0) - 1) AS value
FROM returns WHERE $__timeFilter(date::timestamp AT TIME ZONE 'UTC') ORDER BY date,ticker;

-- QQQ Daily Volume (Time series)
SELECT date::timestamp AT TIME ZONE 'UTC' AS "time", volume AS "QQQ Volume"
FROM kafka_market.daily_prices WHERE ticker = 'QQQ'
AND $__timeFilter(date::timestamp AT TIME ZONE 'UTC') ORDER BY date;
