{% macro calculate_pct_change(current_col, previous_col) %}
    safe_divide(({{ current_col }} - {{ previous_col }}), nullif({{ previous_col }}, 0))
{% endmacro %}
