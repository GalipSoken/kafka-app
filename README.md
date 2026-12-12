# Kafka Market Signals

An educational market-data engineering project using Apache Kafka, Python, Supabase (PostgreSQL) and Grafana. It collects daily and one-minute OHLCV data for QQQ and the VIX index from Yahoo Finance.

```mermaid
flowchart LR
    Y[Yahoo Finance] --> P[Python producers] --> K[Apache Kafka]
    K --> C[Python consumers] --> D[(PostgreSQL)] --> G[Grafana]
    K --> U[Kafka UI]
    K -. planned .-> F[Apache Flink]
```

## Project status

- Layer 1: data collection, storage, recovery and data quality checks implemented in the original deployment.
- Layer 1.5: Kafka UI, authenticated remote access, Grafana and Market Overview dashboard implemented; final maintenance checks remain.
- Layer 1.6: Apache Flink planned, not implemented.
- Layers 2–7: feature engineering, signals, backtesting, real-time analytics, visualization and alerts planned.

## Documentation

| Section | Description |
|---|---|
| [Setup](docs/01-setup.md) | VPS, Docker, Kafka and topics |
| [Pipeline](docs/02-pipeline.md) | Collection, persistence, scheduling and recovery |
| [Monitoring and security](docs/03-monitoring-security.md) | Kafka UI, Grafana and public-safe configuration |
| [Python](docs/python/README.md) | Producer, consumer and feature examples |
| [SQL](docs/sql/README.md) | Schema, database roles, quality checks and dashboard queries |

This public repository is a sanitized reconstruction of the architecture and illustrative code, not an exact copy of the deployed source. The examples have not been integration-tested against the live deployment. Yahoo Finance data can be delayed, missing or revised; this is not an execution-grade trading feed. No live endpoints or credentials are published.
