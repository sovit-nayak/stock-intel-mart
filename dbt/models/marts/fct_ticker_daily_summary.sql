with daily_prices as (

    select
        ticker,
        price_date,
        sector,
        is_benchmark,
        avg(close_price) as avg_close_price,
        avg(pct_change_1d) as pct_change_1d,
        avg(volatility_7d) as volatility_7d
    from {{ ref('fct_stock_prices') }}
    group by 1, 2, 3, 4

),

macro as (

    select
        observation_date,
        indicator_code,
        indicator_value
    from {{ ref('stg_macro_indicators') }}

),

-- Fed funds rate is the daily-grain indicator we join directly.
-- CPI/UNRATE are monthly; fill-forward strategy documented in docs/ssot.md
-- rather than interpolated here.
fed_funds as (

    select
        observation_date,
        indicator_value as fed_funds_rate
    from macro
    where indicator_code = 'FEDFUNDS'

),

joined as (

    select
        dp.ticker,
        dp.price_date,
        dp.sector,
        dp.is_benchmark,
        dp.avg_close_price,
        dp.pct_change_1d,
        dp.volatility_7d,
        ff.fed_funds_rate
    from daily_prices dp
    left join fed_funds ff
        on dp.price_date = ff.observation_date

)

select * from joined
