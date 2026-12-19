{% macro clean_text(col) %}
    REPLACE(
        TRANSLATE(
            LOWER({{ col }}),
            'áàâãäéèêëíìîïóòôõöúùûüçñ',
            'aaaaaeeeeiiiiooooouuuucn'
        ),
        ' ', '_'
    )
{% endmacro %}