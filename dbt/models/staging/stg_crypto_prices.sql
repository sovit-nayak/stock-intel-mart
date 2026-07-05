with source as (

    select * from {{ source('raw_crypto_prices', 'prices') }}

),

renamed as (

    select
        coin_id,               -- e.g. bitcoin, ethereum
        cast(price_timestamp as timestamp) as price_timestamp,
        cast(price_usd as numeric) as price_usd,
        _fivetran_synced as loaded_at

    from source

)

select * from renamed
