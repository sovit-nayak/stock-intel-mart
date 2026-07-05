{% snapshot snap_stock_prices %}

{{
    config(
        target_schema='snapshots',
        unique_key='ticker',
        strategy='timestamp',
        updated_at='price_timestamp',
    )
}}

select
    ticker,
    price_timestamp,
    close_price,
    open_price
from {{ source('raw_stock_prices', 'prices') }}

{% endsnapshot %}
