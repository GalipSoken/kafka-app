# 01 — Apache Kafka setup

## Installation sequence

1. Provision an Ubuntu VPS; configure SSH key authentication, updates, firewall and a small swap area.
2. Install Docker Engine and Docker Compose. Portainer is optional for container administration.
3. Deploy a single Kafka broker/controller in KRaft mode (no ZooKeeper). The original deployment used Apache Kafka 4.2.2.
4. Configure a private Docker network, persistent Kafka data volume, internal advertised listener and resource limits. Do not publish the broker to the internet.
5. Configure retention (original design: seven days and approximately 1 GiB per partition); monitor disk consumption. Retention is not a historical archive.
6. Deploy Kafka UI on a loopback-only port and enable authentication.
7. Create topics and test message production/consumption before connecting market data.
8. Deploy Python producers and consumers on the private network; connect PostgreSQL using TLS and restricted credentials.
9. Verify topic offsets, consumer lag, database writes and restart behavior.

## Topics

| Topic | Purpose | Status |
|---|---|---|
| market.prices.daily | Daily OHLCV | Active |
| market.prices.minute | One-minute OHLCV | Active |
| market.errors | Invalid records / dead-letter events | Active design |
| market.features.daily | Derived indicators | Reserved |
| market.signals.daily | Strategy output | Reserved |

The original single-broker design used two partitions and replication factor one for market topics. This provides no broker-level high availability. Use ticker as the message key for per-ticker partition ordering; event-time order still requires handling late records.

## Verification

- Broker reachable from application containers using the internal listener.
- Topics present and producer delivery acknowledged.
- Consumers persist records before committing offsets.
- Containers recover after restarts and Kafka storage persists.

This is an installation overview, not a copy of the private Compose configuration. Official reference: https://kafka.apache.org/documentation/
