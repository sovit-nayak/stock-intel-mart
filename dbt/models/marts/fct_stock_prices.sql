select
    p.ticker,
    p.price_timestamp,
    date(p.price_timestamp) as price_date,
    p.open_price,
    p.close_price,
    p.pct_change_intraday,
    p.pct_change_1d,
    p.moving_avg_7d,
    p.moving_avg_30d,
    p.is_above_moving_avg,
    p.volatility_7d,
    t.sector,
    t.is_benchmark
from {{ ref('int_price_changes') }} p
left join {{ ref('dim_ticker') }} t
    on p.ticker = t.ticker
