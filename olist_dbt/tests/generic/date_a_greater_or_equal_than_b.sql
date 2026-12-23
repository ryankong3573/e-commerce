{% test date_a_greater_or_equal_than_b(model, column_a, column_b) %}

SELECT * 
FROM {{model}}
WHERE {{column_a}} < {{column_b}}

{% endtest %}