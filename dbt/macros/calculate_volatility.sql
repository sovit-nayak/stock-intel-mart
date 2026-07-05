{% macro calculate_volatility(return_col, partition_by, order_by, window_size) %}
    stddev({{ return_col }}) over (
        partition by {{ partition_by }}
        order by {{ order_by }}
        rows between {{ window_size - 1 }} preceding and current row
    )
{% endmacro %}
