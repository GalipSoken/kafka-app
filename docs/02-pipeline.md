# 02 — Data pipeline

## Collection and persistence

1. Collect QQQ and ^VIX OHLCV with yfinance. Use explicit adjustment settings and UTC timestamps for intraday data.
2. Publish JSON events keyed by ticker to daily/minute Kafka topics. Include interval, source, event identifier and ingestion time.
3. Daily collection overlaps recent sessions to capture corrections; minute collection polls periodically and replays recent history on recovery.
4. Consumers validate events, write to PostgreSQL with UPSERT, then commit Kafka offsets. Database failures must not acknowledge unpersisted events.
5. Use `(date,ticker)` and `(timestamp,ticker)` primary keys. Guard updates against older ingestion timestamps.
6. Route malformed messages to a restricted dead-letter topic; acknowledge only after confirmed delivery. Avoid logging secrets.

## Scheduling and recovery

- Daily incremental collection: two scheduled runs per day; original design used 02:00 and 06:00 Europe/Istanbul.
- Minute collection: continuous service with 60-second polling, recent-history recovery and a small bar-finalization delay.
- Market calendar: NASDAQ sessions for QQQ and an appropriate CBOE calendar for VIX, with explicit exceptional-session handling.
- Gap detection: compare expected session observations with stored records and retry missing intervals.
- Quality checks: missing observations, OHLC consistency, uniqueness and source reconciliation.
- Health checks: broker and database availability, consumer lag, container restarts and scheduled job status.
- Serialize overlapping recovery jobs using a lock; persistent systemd timers recover missed runs.

## Reliability and limitations

The original deployment validated replay and idempotent persistence. Kafka-to-database delivery is at-least-once with idempotent writes, not a distributed exactly-once transaction. Yahoo data delays and revisions remain possible. Kafka retention and database backups are separate concerns. The public Python samples illustrate the main flow but do not recreate the full scheduler, market-calendar engine or recovery service.

Next: Flink infrastructure, stateful features and event-time processing. Historical data beyond Kafka retention must be loaded from PostgreSQL when initializing long-window features.
