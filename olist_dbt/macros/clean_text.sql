{% macro clean_text(col) %}

    TRANSLATE(
        LOWER(TRIM({{ col }})),
        'áàâãäéèêëíìîïóòôõöúùûüçñ -',
        'aaaaaeeeeiiiiooooouuuucn__'
    )
{% endmacro %}