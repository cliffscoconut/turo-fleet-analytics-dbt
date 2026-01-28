-- This macro converts a money-formatted string (e.g., '$1,234.56' or '($1,234.56)')
-- into a decimal number, handling currency symbols, commas, and negative values.

{% macro money_to_decimal(col) %}
    try_to_decimal(
        replace(
            replace(
                replace(
                    replace({{ col }}, '$',''),
                ',',''),
                '(', '-'),
            ')',''),
        18, 2
    )
{% endmacro %}

-- Usage example:
-- select
--     {{ money_to_decimal('TOTAL_EARNINGS') }} as total_earnings
-- from your_table
-- ;