# Stock Intel Mart

Multi-source data engineering project tracking stock prices, macro indicators, and crypto
reference prices, transformed into a conformed dimensional model with dbt, orchestrated by
Airflow, ingested via Fivetran, running on GCP/BigQuery.

## Architecture

```
Alpha Vantage / FRED / CoinGecko  --(Fivetran)-->  BigQuery (raw)
                                                        |
                                                  Airflow (orchestration only:
                                                  waits on Fivetran sync, triggers dbt)
                                                        |
                                                       dbt
                                              staging -> intermediate -> marts
                                                        |
                                              BigQuery (analytics-ready marts)
```

## Data Sources

| Source | Grain | Ingestion |
|---|---|---|
| Stock Prices (Alpha Vantage / Twelve Data) | 1 row per ticker per intraday pull | Fivetran |
| Macro Indicators (FRED) | 1 row per indicator per day/month | Fivetran |
| Crypto Prices (CoinGecko) | 1 row per coin per intraday pull | Fivetran |

See `docs/ssot.md` for the full single source of truth document (business context, grain,
dimensions, metric definitions, edge cases).

## Repo Structure

```
dbt/                  dbt project (models, seeds, snapshots, macros, tests)
dags/                 Airflow DAGs (orchestration only)
docs/                 SSOT and reference docs
.github/workflows/    CI (dbt build/test on PR)
```

## Branching / GitOps

- `main` — production, protected, PR-only
- `dev` — integration branch
- `feature/*` — one branch per unit of work, PR into `dev`, then `dev` -> `main`

## Setup

See `docs/setup.md` for step-by-step environment setup (GCP, Fivetran, dbt profile, Airflow).
