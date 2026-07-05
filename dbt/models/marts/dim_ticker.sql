select
    ticker,
    company_name,
    sector,
    exchange,
    currency,
    is_benchmark
from {{ ref('ticker_reference') }}
