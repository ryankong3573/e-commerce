{% test city_in_one_state(model, column_name, state_column) %}

SELECT
    {{ column_name }},
    COUNT(DISTINCT {{ state_column }}) AS num_states
FROM {{ model }}
GROUP BY {{ column_name }}
HAVING COUNT(DISTINCT {{ state_column }}) > 1

{% endtest %}