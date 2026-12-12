"""Planned batch feature prototype; not deployed or a trading strategy."""
import numpy as np
import pandas as pd


def calculate_features(prices: pd.DataFrame) -> pd.DataFrame:
    """Input columns: date, ticker, close. One row per date/ticker."""
    if prices.duplicated(["date", "ticker"]).any():
        raise ValueError("Duplicate price keys")
    df = prices.sort_values(["ticker", "date"]).copy()
    g = df.groupby("ticker")["close"]
    df["return_1d"] = g.pct_change(fill_method=None)
    for n in (20, 50, 200):
        df[f"sma_{n}"] = g.transform(lambda s: s.rolling(n).mean())
        df[f"ema_{n}"] = g.transform(lambda s: s.ewm(span=n, adjust=False, min_periods=n).mean())
    df["volatility_21d"] = df.groupby("ticker")["return_1d"].transform(
        lambda s: s.rolling(21).std() * np.sqrt(252))
    df["drawdown"] = df["close"] / g.cummax() - 1
    return df
