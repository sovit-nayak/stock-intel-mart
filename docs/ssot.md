# SSOT: Stock Intel Mart

## 1. Business Context
Personal investing/watchlist tool. Track price behavior across tickers, correlate with macro
conditions, and surface signals (moving averages, RSI, volatility, beta) for entry/exit decisions.

## 2. Data Sources (facts land at native grain, joined downstream)

| Fact | Source | Grain |
|---|---|---|
| fct_stock_prices | Alpha Vantage / Twelve Data via Fivetran | 1 row per ticker per intraday pull |
| fct_macro_indicators | FRED API via Fivetran | 1 row per indicator per day/month |
| fct_crypto_prices | CoinGecko via Fivetran | 1 row per coin per intraday pull |

## 3. Conformed Dimensions
- `dim_ticker` — ticker, company, sector, exchange, currency (seed; includes SPY as benchmark)
- `dim_date` — date spine, `is_market_holiday`, fiscal periods
- `dim_sector` — sector-level rollup

## 4. Metrics / KPIs

| Metric | Definition |
|---|---|
| pct_change_intraday | (current_price - open_price) / open_price |
| pct_change_1d | (current_price - prev_close) / prev_close |
| moving_avg_7d / 30d | rolling average of close price |
| is_above_moving_avg | boolean, current_price > moving_avg_30d |
| volatility_7d | stddev of daily returns, trailing 7 days |
| rsi_14 | 14-day relative strength index |
| beta_vs_market | covariance(ticker returns, SPY returns) / variance(SPY returns) |
| macro_rate_sensitivity | correlation between ticker returns and Fed funds rate changes |

## 5. Known Edge Cases
- Market holidays -> null price rows; do not treat as 0% change
- Stock splits -> price discontinuity; flag with an adjustment indicator, not a real return
- Macro grain mismatch: CPI is monthly, Fed funds rate is ~daily -> documented fill-forward
  strategy at the mart layer, not silently interpolated upstream

## 6. Mart Layer
`fct_ticker_daily_summary` — one row per ticker per day, left-joining macro indicators onto the
price fact via `dim_date`. Answers: "which tickers are rate-sensitive," "how does volatility
shift around rate decisions."

## 7. Owner
Sovit — stakeholder and analyst/DE side both.
