with stock_prices as (

    select * from {{ ref('stg_stock_prices') }}

),

with_prev_close as (

    select
        *,
        lag(close_price) over (
            partition by ticker order by price_timestamp
        ) as prev_close_price
    from stock_prices

),

calculated as (

    select
        ticker,
        price_timestamp,
        open_price,
        close_price,
        prev_close_price,
        {{ calculate_pct_change('close_price', 'open_price') }} as pct_change_intraday,
        {{ calculate_pct_change('close_price', 'prev_close_price') }} as pct_change_1d,
        {{ calculate_moving_avg('close_price', 'ticker', 'price_timestamp', 7) }} as moving_avg_7d,
        {{ calculate_moving_avg('close_price', 'ticker', 'price_timestamp', 30) }} as moving_avg_30d
    from with_prev_close

),

with_volatility as (

    select
        *,
        {{ calculate_volatility('pct_change_1d', 'ticker', 'price_timestamp', 7) }} as volatility_7d,
        case when close_price > moving_avg_30d then true else false end as is_above_moving_avg
    from calculated

)

select * from with_volatility
