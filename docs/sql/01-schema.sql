CREATE SCHEMA IF NOT EXISTS kafka_market;
CREATE TABLE IF NOT EXISTS kafka_market.daily_prices (
    date DATE NOT NULL,
    ticker VARCHAR(20) NOT NULL,
    event_id VARCHAR(100) NOT NULL,
    open DOUBLE PRECISION NOT NULL,
    high DOUBLE PRECISION NOT NULL,
    low DOUBLE PRECISION NOT NULL,
    close DOUBLE PRECISION NOT NULL,
    adj_close DOUBLE PRECISION,
    volume BIGINT,
    source VARCHAR(50) NOT NULL,
    interval VARCHAR(10) NOT NULL DEFAULT '1d',
    ingested_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    kafka_topic VARCHAR(100),
    kafka_partition INTEGER,
    kafka_offset BIGINT,
    PRIMARY KEY (date, ticker)
);
CREATE TABLE IF NOT EXISTS kafka_market.minute_prices (
    timestamp TIMESTAMPTZ NOT NULL,
    ticker VARCHAR(20) NOT NULL,
    event_id VARCHAR(100) NOT NULL,
    open DOUBLE PRECISION NOT NULL,
    high DOUBLE PRECISION NOT NULL,
    low DOUBLE PRECISION NOT NULL,
    close DOUBLE PRECISION NOT NULL,
    adj_close DOUBLE PRECISION,
    volume BIGINT,
    source VARCHAR(50) NOT NULL,
    interval VARCHAR(10) NOT NULL DEFAULT '1m',
    ingested_at TIMESTAMPTZ NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    kafka_topic VARCHAR(100),
    kafka_partition INTEGER,
    kafka_offset BIGINT,
    PRIMARY KEY (timestamp, ticker)
);
CREATE INDEX IF NOT EXISTS daily_ticker_date_idx ON kafka_market.daily_prices (ticker, date DESC);
CREATE INDEX IF NOT EXISTS minute_ticker_time_idx ON kafka_market.minute_prices (ticker, timestamp DESC);
ALTER TABLE kafka_market.daily_prices ENABLE ROW LEVEL SECURITY;
ALTER TABLE kafka_market.minute_prices ENABLE ROW LEVEL SECURITY;
