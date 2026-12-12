-- Planlanan göstergeler: örnek sorgular; devreye alınmış dashboard değildir.
-- Tam gözlem penceresi gerektirir; grafik tarih filtresinden önce hesaplayın.
WITH p AS (
 SELECT date,ticker,close,LAG(close) OVER (PARTITION BY ticker ORDER BY date) AS previous_close
 FROM kafka_market.daily_prices
), r AS (
 SELECT *,close/NULLIF(previous_close,0)-1 AS ret FROM p
)
SELECT date,ticker,close,
 CASE WHEN COUNT(close) OVER w=20 THEN AVG(close) OVER w END AS sma20,
 CASE WHEN COUNT(ret) OVER v=21 THEN STDDEV_SAMP(ret) OVER v * SQRT(252.0) END AS annualized_volatility21,
 close/NULLIF(MAX(close) OVER (PARTITION BY ticker ORDER BY date),0)-1 AS drawdown
FROM r
WINDOW w AS (PARTITION BY ticker ORDER BY date ROWS BETWEEN 19 PRECEDING AND CURRENT ROW),
       v AS (PARTITION BY ticker ORDER BY date ROWS BETWEEN 20 PRECEDING AND CURRENT ROW);
-- Ortak gözlem tarihlerinde varlıklar arası getiriler (getirilerden önce fiyat tarihlerini eşleştirin).
WITH aligned AS (
 SELECT q.date,q.close AS qqq,v.close AS vix
 FROM kafka_market.daily_prices q JOIN kafka_market.daily_prices v ON q.date=v.date
 WHERE q.ticker='QQQ' AND v.ticker='^VIX'
), r AS (
 SELECT date,qqq/NULLIF(LAG(qqq) OVER (ORDER BY date),0)-1 AS qret,
 vix/NULLIF(LAG(vix) OVER (ORDER BY date),0)-1 AS vret FROM aligned
)
SELECT date,CASE WHEN COUNT(qret) OVER w=21 THEN CORR(qret,vret) OVER w END AS correlation21
FROM r WINDOW w AS (ORDER BY date ROWS BETWEEN 20 PRECEDING AND CURRENT ROW);
