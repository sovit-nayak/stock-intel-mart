with source as (

    select * from {{ source('raw_stock_prices', 'prices') }}

),

renamed as (

    select
        ticker,
        cast(price_timestamp as timestamp) as price_timestamp,
        cast(open_price as numeric) as open_price,
        cast(high_price as numeric) as high_price,
        cast(low_price as numeric) as low_price,
        cast(close_price as numeric) as close_price,
        cast(volume as int64) as volume,
        _fivetran_synced as loaded_at

    from source

)

select * from renamed
