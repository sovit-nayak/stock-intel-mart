-- Fails if a ticker's day-over-day change exceeds 50% without being a known split
-- (a real split should be handled upstream with an adjustment flag, not silently pass this test)
select *
from {{ ref('int_price_changes') }}
where abs(pct_change_1d) > 0.5
