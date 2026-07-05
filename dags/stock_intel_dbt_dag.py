"""
stock_intel_dbt_dag.py

Orchestration-only DAG. Fivetran owns extraction/loading; this DAG waits for each
connector's sync to complete, then triggers the dbt run/test/snapshot sequence.

Requires the `airflow-provider-fivetran` package for FivetranOperator/FivetranSensor.
"""

from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator

try:
    from fivetran_provider.operators.fivetran import FivetranOperator
    from fivetran_provider.sensors.fivetran import FivetranSensor
except ImportError:
    FivetranOperator = None
    FivetranSensor = None

DBT_PROJECT_DIR = "/opt/airflow/dbt"
DBT_PROFILES_DIR = "/opt/airflow/dbt"

default_args = {
    "owner": "sovit",
    "retries": 2,
    "retry_delay": timedelta(minutes=5),
}

with DAG(
    dag_id="stock_intel_dbt_pipeline",
    default_args=default_args,
    description="Waits on Fivetran syncs, then runs dbt build for stock_intel_mart",
    schedule_interval="*/30 9-16 * * 1-5",  # every 30 min, market hours, weekdays
    start_date=datetime(2026, 1, 1),
    catchup=False,
    tags=["dbt", "fivetran", "stock_intel_mart"],
) as dag:

    wait_for_stock_prices_sync = FivetranSensor(
        task_id="wait_for_stock_prices_sync",
        fivetran_conn_id="fivetran_default",
        connector_id="REPLACE_WITH_STOCK_PRICES_CONNECTOR_ID",
    )

    wait_for_macro_sync = FivetranSensor(
        task_id="wait_for_macro_sync",
        fivetran_conn_id="fivetran_default",
        connector_id="REPLACE_WITH_FRED_CONNECTOR_ID",
    )

    wait_for_crypto_sync = FivetranSensor(
        task_id="wait_for_crypto_sync",
        fivetran_conn_id="fivetran_default",
        connector_id="REPLACE_WITH_COINGECKO_CONNECTOR_ID",
    )

    dbt_seed = BashOperator(
        task_id="dbt_seed",
        bash_command=f"dbt seed --project-dir {DBT_PROJECT_DIR} --profiles-dir {DBT_PROFILES_DIR}",
    )

    dbt_run = BashOperator(
        task_id="dbt_run",
        bash_command=f"dbt run --project-dir {DBT_PROJECT_DIR} --profiles-dir {DBT_PROFILES_DIR}",
    )

    dbt_test = BashOperator(
        task_id="dbt_test",
        bash_command=f"dbt test --project-dir {DBT_PROJECT_DIR} --profiles-dir {DBT_PROFILES_DIR}",
    )

    dbt_snapshot = BashOperator(
        task_id="dbt_snapshot",
        bash_command=f"dbt snapshot --project-dir {DBT_PROJECT_DIR} --profiles-dir {DBT_PROFILES_DIR}",
    )

    [wait_for_stock_prices_sync, wait_for_macro_sync, wait_for_crypto_sync] >> dbt_seed
    dbt_seed >> dbt_run >> dbt_test >> dbt_snapshot
