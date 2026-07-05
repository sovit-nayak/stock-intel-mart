with source as (

    select * from {{ source('raw_macro_indicators', 'indicators') }}

),

renamed as (

    select
        indicator_code,       -- e.g. FEDFUNDS, CPIAUCSL, UNRATE
        cast(observation_date as date) as observation_date,
        cast(indicator_value as numeric) as indicator_value,
        _fivetran_synced as loaded_at

    from source

)

select * from renamed
