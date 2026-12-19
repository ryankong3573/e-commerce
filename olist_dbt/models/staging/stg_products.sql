WITH standardised_columns AS (
    SELECT * EXCLUDE PRODUCT_CATEGORY_NAME,
    {{clean_text("PRODUCT_CATEGORY_NAME")}} AS category_name
    FROM {{source("RAW_DATA","OLIST_PRODUCTS_DATASET")}}
)
SELECT * FROM standardised_columns