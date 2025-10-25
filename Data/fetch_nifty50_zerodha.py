#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
Download Nifty 50 historical daily data using Zerodha enctoken (no API key needed).
"""

import requests
import pandas as pd
from datetime import datetime, timedelta
import time
import os
import argparse
import io


# ---------- NIFTY 50 list ----------
'''NIFTY50_SYMBOLS = [
    "ADANIENT","ADANIPORTS","APOLLOHOSP","ASIANPAINT","AXISBANK","BAJAJ-AUTO","BAJFINANCE",
    "BAJAJFINSV","BHARTIARTL","BPCL","BRITANNIA","CIPLA","COALINDIA","DIVISLAB","DRREDDY",
    "EICHERMOT","GRASIM","HCLTECH","HDFCBANK","HDFCLIFE","HEROMOTOCO","HINDALCO","HINDUNILVR",
    "ICICIBANK","INDUSINDBK","INFY","ITC","JSWSTEEL","KOTAKBANK","LT","M&M","MARUTI",
    "NESTLEIND","NTPC","ONGC","POWERGRID","RELIANCE","SBILIFE","SBIN","SHREECEM","SUNPHARMA",
    "TATACONSUM","TATAMOTORS","TATASTEEL","TCS","TECHM","TITAN","ULTRACEMCO","UPL","WIPRO"
]
'''
NIFTY50_SYMBOLS = [
    "WIPRO"
]
# ---------- Helper Functions ----------

def get_args():
    ap = argparse.ArgumentParser()
    ap.add_argument("--enctoken", type=str, required=False, default=os.getenv("KITE_ENCTOKEN"),
                    help="Zerodha enctoken value (can set env var KITE_ENCTOKEN)")
    ap.add_argument("--days", type=int, default=90, help="Number of past days (default: 90)")
    ap.add_argument("--output", type=str, default="nifty50_data.csv", help="Output CSV file name")
    ap.add_argument("--sleep", type=float, default=0.25, help="Delay between requests (sec)")
    return ap.parse_args()

def get_instruments_df(enctoken):
    """Fetch all NSE instruments to map tradingsymbol → instrument_token"""
    url = "https://api.kite.trade/instruments"
    headers = {"Authorization": f"enctoken {enctoken}"}
    resp = requests.get(url, headers=headers)
    if resp.status_code != 200:
        raise Exception(f"Failed to fetch instruments: {resp.text}")
    df = pd.read_csv(io.StringIO(resp.text))
    df = df[df["exchange"] == "NSE"]
    return df

def get_historical_data(enctoken, instrument_token, from_date, to_date):
    """Fetch historical OHLC data for given instrument_token"""
    url = f"https://api.kite.trade/instruments/historical/{instrument_token}/day"
    headers = {"Authorization": f"enctoken {enctoken}"}
    params = {
        "from": from_date.strftime("%Y-%m-%d"),
        "to": to_date.strftime("%Y-%m-%d"),
    }
    r = requests.get(url, headers=headers, params=params)
    if r.status_code != 200:
        return None
    data = r.json().get("data", {}).get("candles", [])
    df = pd.DataFrame(data, columns=["date", "open", "high", "low", "close", "volume"])
    return df

# ---------- Main ----------

def main():
    args = get_args()
    enctoken = args.enctoken
    if not enctoken:
        raise Exception("❌ enctoken is required. Pass via --enctoken or env KITE_ENCTOKEN")

    from_date = datetime.now() - timedelta(days=args.days)
    to_date = datetime.now()

    print("Fetching NSE instrument list...")
    instruments_df = get_instruments_df(enctoken)
    sym_map = {row["tradingsymbol"]: row["instrument_token"] for _, row in instruments_df.iterrows()}

    all_data = []
    missing = []

    print(f"Fetching {len(NIFTY50_SYMBOLS)} symbols for {args.days} days...")

    for sym in NIFTY50_SYMBOLS:
        token = sym_map.get(sym) or sym_map.get(sym.replace("-", ""))
        if not token:
            print(f"[skip] Token not found for {sym}")
            missing.append(sym)
            continue

        df = get_historical_data(enctoken, token, from_date, to_date)
        if df is None or df.empty:
            print(f"[warn] No data for {sym}")
            continue
        df.insert(0, "symbol", sym)
        all_data.append(df)
        print(f"[ok] {sym}: {len(df)} rows")
        time.sleep(args.sleep)

    if not all_data:
        print("No data fetched!")
        return

    final_df = pd.concat(all_data, ignore_index=True)
    final_df.to_csv(args.output, index=False)
    print(f"\n✅ Saved {len(final_df)} rows to {args.output}")

    if missing:
        print("\nSymbols not found:", ", ".join(missing))


if __name__ == "__main__":
    main()
