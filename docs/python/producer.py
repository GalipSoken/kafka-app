"""Tek seferlik eğitim amaçlı piyasa verisi producer; çalışan zamanlayıcı değildir."""
import json
import os
import sys
from datetime import datetime, timedelta, timezone
from zoneinfo import ZoneInfo

import pandas as pd
import yfinance as yf
from confluent_kafka import Producer


def main(interval: str) -> None:
    if interval not in {"1d", "1m"}:
        raise ValueError("Expected 1d or 1m")
    producer = Producer({"bootstrap.servers": os.environ["KAFKA_BOOTSTRAP_SERVERS"],
                         "enable.idempotence": True, "acks": "all"})
    topic = "market.prices.daily" if interval == "1d" else "market.prices.minute"
    failures = []

    def delivered(error, message):
        if error is not None:
            failures.append(str(error))

    for ticker in ("^VIX", "QQQ"):
        bars = yf.Ticker(ticker).history(period="1y" if interval == "1d" else "5d",
                                        interval=interval, auto_adjust=False)
        if bars.empty:
            raise RuntimeError(f"No data for {ticker}")
        for stamp, row in bars.iterrows():
            if interval == "1d":
                key = "date"
                if stamp.date() >= datetime.now(ZoneInfo("America/New_York")).date():
                    continue
                value = stamp.date().isoformat()
            else:
                key = "timestamp"
                stamp = stamp.tz_convert("UTC")
                if stamp > datetime.now(timezone.utc) - timedelta(minutes=2):
                    continue
                value = stamp.isoformat()
            if any(pd.isna(row[c]) for c in ("Open", "High", "Low", "Close")):
                continue
            event = {key: value, "ticker": ticker, "event_id": f"{ticker}:{interval}:{value}",
                     "source": "yahoo_finance", "interval": interval,
                     "ingested_at": datetime.now(timezone.utc).isoformat()}
            for column in ("Open", "High", "Low", "Close", "Adj Close", "Volume"):
                val = row.get(column)
                event[column.lower().replace(" ", "_")] = (None if pd.isna(val) else
                    int(val) if column == "Volume" else float(val))
            producer.produce(topic, key=ticker, value=json.dumps(event, allow_nan=False),
                             on_delivery=delivered)
            producer.poll(0)
    if producer.flush(30) or failures:
        raise RuntimeError("Kafka delivery did not complete")


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "1d")
