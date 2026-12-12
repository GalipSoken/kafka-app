"""Eğitim amaçlı consumer: hatada dur, önce kaydet, sonra commit et."""
import json
import math
import os
from datetime import date, datetime

import psycopg2
from psycopg2 import sql
from confluent_kafka import Consumer

TOPICS = {"market.prices.daily": ("daily_prices", "date", "1d"),
          "market.prices.minute": ("minute_prices", "timestamp", "1m")}


def persist(conn, msg):
    table, key, interval = TOPICS[msg.topic()]
    event = json.loads(msg.value())
    if event["ticker"] not in {"^VIX", "QQQ"} or event["interval"] != interval:
        raise ValueError("Invalid ticker or interval")
    if key == "date":
        date.fromisoformat(event[key])
    else:
        if datetime.fromisoformat(event[key]).utcoffset() is None:
            raise ValueError("Timestamp needs timezone")
    if datetime.fromisoformat(event["ingested_at"]).utcoffset() is None:
        raise ValueError("Ingestion time needs timezone")
    o, h, l, c = (float(event[x]) for x in ("open", "high", "low", "close"))
    if not all(math.isfinite(x) and x > 0 for x in (o,h,l,c)) or not l <= min(o,c) <= max(o,c) <= h:
        raise ValueError("Invalid OHLC")
    event.update(kafka_topic=msg.topic(), kafka_partition=msg.partition(), kafka_offset=msg.offset())
    columns = [key, "ticker", "event_id", "open", "high", "low", "close", "adj_close", "volume",
               "source", "interval", "ingested_at", "kafka_topic", "kafka_partition", "kafka_offset"]
    updates = [sql.SQL("{} = EXCLUDED.{}").format(sql.Identifier(c), sql.Identifier(c))
               for c in columns[2:]]
    query = sql.SQL("""INSERT INTO kafka_market.{} AS target ({}) VALUES ({})
        ON CONFLICT ({}, ticker) DO UPDATE SET {}, updated_at = NOW()
        WHERE EXCLUDED.ingested_at >= target.ingested_at""").format(
        sql.Identifier(table), sql.SQL(", ").join(map(sql.Identifier, columns)),
        sql.SQL(", ").join(sql.Placeholder() for _ in columns), sql.Identifier(key),
        sql.SQL(", ").join(updates))
    with conn:
        with conn.cursor() as cur:
            cur.execute(query, [event[c] for c in columns])


def main():
    conn = psycopg2.connect(sslmode=os.environ.get("PGSSLMODE", "require"))
    consumer = Consumer({"bootstrap.servers": os.environ["KAFKA_BOOTSTRAP_SERVERS"],
                         "group.id": os.environ.get("KAFKA_GROUP_ID", "market-example-writer"),
                         "auto.offset.reset": "earliest", "enable.auto.commit": False,
                         "enable.auto.offset.store": False})
    try:
        consumer.subscribe(list(TOPICS))
        while True:
            msg = consumer.poll(1.0)
            if msg is None:
                continue
            if msg.error():
                raise RuntimeError(str(msg.error()))
            persist(conn, msg)
            consumer.commit(message=msg, asynchronous=False)
    finally:
        consumer.close()
        conn.close()


if __name__ == "__main__":
    main()
