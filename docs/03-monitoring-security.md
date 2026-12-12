# 03 — Monitoring and security

## Access

- Kafka UI for topics, partitions, messages and consumer groups.
- Grafana for read-only PostgreSQL queries and financial visualization.
- Bind administrative HTTP services to loopback; use authenticated HTTPS access through a tunnel/reverse proxy. Require application authentication as an additional layer.
- Restrict SSH to authorized keys; keep broker and database endpoints private where possible.
- Separate writer and reader roles; enable row-level security and use TLS for remote PostgreSQL connections.
- Store credentials in environment variables or mounted secrets; never commit live `.env` files, tokens, hostnames, IP addresses, tunnel IDs or private keys.
- Back up source and database separately; exclude credentials from public backups and rotate any exposed secrets.

## Market Overview dashboard

The original dashboard has ten panels: latest VIX and QQQ prices, daily change for each, daily price history for each, minute price history for each, daily returns comparison and QQQ volume. Daily charts use a 90-day dashboard range; minute charts use a 24-hour relative override. Use relative rather than absolute dashboard time ranges for overrides. Time zone: Europe/Istanbul; refresh: one minute.

See [Grafana queries](sql/03-grafana.sql). Use a read-only data source, Table format for stat values and Time series format for dated series. The original dashboard is not exported here because JSON exports may contain deployment identifiers.

Technical Analysis, Risk & Volatility and Cross Asset Analysis are planned. No Flink deployment or advanced dashboard completion is claimed.
