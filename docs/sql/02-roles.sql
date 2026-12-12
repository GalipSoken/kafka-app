-- One-time reference setup, run as authorized administrator in a fresh test DB.
-- NOLOGIN until passwords and access are provisioned securely out of band.
CREATE ROLE kafka_writer NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS CONNECTION LIMIT 5;
CREATE ROLE grafana_reader NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS CONNECTION LIMIT 5;
GRANT USAGE ON SCHEMA kafka_market TO kafka_writer, grafana_reader;
GRANT SELECT, INSERT, UPDATE ON kafka_market.daily_prices, kafka_market.minute_prices TO kafka_writer;
GRANT SELECT ON kafka_market.daily_prices, kafka_market.minute_prices TO grafana_reader;
CREATE POLICY writer_daily_select ON kafka_market.daily_prices FOR SELECT TO kafka_writer USING (true);
CREATE POLICY writer_daily_insert ON kafka_market.daily_prices FOR INSERT TO kafka_writer WITH CHECK (true);
CREATE POLICY writer_daily_update ON kafka_market.daily_prices FOR UPDATE TO kafka_writer USING (true) WITH CHECK (true);
CREATE POLICY writer_minute_select ON kafka_market.minute_prices FOR SELECT TO kafka_writer USING (true);
CREATE POLICY writer_minute_insert ON kafka_market.minute_prices FOR INSERT TO kafka_writer WITH CHECK (true);
CREATE POLICY writer_minute_update ON kafka_market.minute_prices FOR UPDATE TO kafka_writer USING (true) WITH CHECK (true);
CREATE POLICY reader_daily_select ON kafka_market.daily_prices FOR SELECT TO grafana_reader USING (true);
CREATE POLICY reader_minute_select ON kafka_market.minute_prices FOR SELECT TO grafana_reader USING (true);
ALTER ROLE grafana_reader SET default_transaction_read_only = on;
ALTER ROLE grafana_reader SET statement_timeout = '30s';
-- Grant CONNECT on the actual database if required; enable LOGIN only after secure password provisioning.
