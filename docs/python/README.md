# Python reference examples

These files are reconstructed educational examples, not the exact deployed v1.15 code. They are intended to explain the producer/consumer contract. Run in an isolated test environment first.

- `producer.py`: fetch daily or minute Yahoo Finance bars and publish keyed JSON events.
- `consumer.py`: validate messages and persist using an idempotent UPSERT before committing offsets. Invalid messages stop processing rather than silently skipping; the original deployment also had a dead-letter path.
- `features.py`: batch indicator prototype, not yet part of the deployed pipeline.

Use Python 3.12 and install dependencies with `pip install -r docs/python/requirements.txt`. Configure the environment from `.env.example` (load/export values yourself; scripts do not automatically load dotenv). Create the database tables and roles using the SQL examples, create Kafka topics, then run the consumer and producer in separate terminals. Use `python docs/python/producer.py 1d` or `python docs/python/producer.py 1m`.

Minute retrieval is a single fetch, not the production scheduler. It excludes the latest two minutes as a conservative finalization rule. Daily fetch excludes the current New York calendar date. Market calendar, recovery, dead-letter delivery and production readiness checks are intentionally not reproduced in these samples.
