# Setup

## 1. Accounts
- GitHub account
- GCP project (e.g. `stock-intel-mart`), billing enabled (free tier is enough)
- Fivetran account (free trial/tier)
- Alpha Vantage API key (alphavantage.co) - instant
- FRED API key (fred.stlouisfed.org/docs/api) - instant
- CoinGecko - no key needed for the free public API

## 2. GCP
1. Create project, note the project ID.
2. Enable BigQuery API.
3. Create a service account with `BigQuery Data Editor` + `BigQuery Job User` roles.
4. Download the service account JSON key. Do NOT commit this file.
5. Create three BigQuery datasets Fivetran will land data into, matching `sources.yml`:
   `fivetran_stock_prices`, `fivetran_fred`, `fivetran_coingecko`.

## 3. Fivetran
1. Create three connectors pointed at BigQuery as the destination:
   - Alpha Vantage (or custom connector via Connector SDK) -> `fivetran_stock_prices`
   - FRED -> `fivetran_fred`
   - CoinGecko -> `fivetran_coingecko`
2. Grab each connector's ID from its settings page - you'll need these for the Airflow DAG.
3. Run a manual "Sync now" on each to confirm data lands before wiring Airflow.

## 4. dbt
1. `pip install dbt-bigquery`
2. Copy `dbt/profiles.yml.example` to `~/.dbt/profiles.yml`, fill in your project ID and
   keyfile path.
3. Edit `dbt/models/staging/sources.yml` - replace `your-gcp-project-id` with your real project.
4. From the `dbt/` directory:
   ```
   dbt deps
   dbt seed
   dbt run
   dbt test
   dbt snapshot
   ```

## 5. Airflow (local, for dev)
Fastest local option is `astro dev` (Astronomer CLI) or plain `docker-compose` - avoid Cloud
Composer for local dev, it's slow to provision and not needed until you're ready to deploy.
1. Install `airflow-provider-fivetran`.
2. Set an Airflow connection `fivetran_default` with your Fivetran API key/secret.
3. Replace the `REPLACE_WITH_..._CONNECTOR_ID` placeholders in
   `dags/stock_intel_dbt_dag.py` with your real Fivetran connector IDs.
4. Drop the `dbt/` folder where your Airflow container can reach it at `/opt/airflow/dbt`
   (mount it via `docker-compose` volumes), then turn the DAG on.

## 6. GitOps flow
```
git checkout dev
git checkout -b feature/your-change
# ...make changes...
git add .
git commit -m "feat: description"
git push -u origin feature/your-change
# open PR into dev -> CI runs dbt build -> merge
# once dev is stable, PR dev -> main
```
