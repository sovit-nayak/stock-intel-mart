-- Fails if any close_price is negative or zero
select *
from {{ ref('stg_stock_prices') }}
where close_price <= 0
