{% test whole_numbers_only(model, except_cols=[]) %}

{% set num_cols = dbt_utils.get_filtered_columns_in_relation(
    from=model,
    except=except_cols
) %}

SELECT *
FROM {{ model }}
WHERE
{% for col in num_cols %}
    {{ col }} % 1 != 0 {% if not loop.last %} OR {% endif %}
{% endfor %}

{% endtest %}