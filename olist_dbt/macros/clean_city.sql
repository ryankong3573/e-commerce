{% macro clean_city(col) %}
    REGEXP_REPLACE({{clean_text(col)}}, '[^a-z0-9]', '')
{% endmacro %}