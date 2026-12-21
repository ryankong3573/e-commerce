WITH standardised_columns as(
    SELECT 
    * EXCLUDE SELLER_CITY,
    {{clean_text('SELLER_CITY')}} AS SELLER_CITY
    FROM {{source("RAW_DATA","OLIST_SELLERS_DATASET")}}
)
SELECT * FROM standardised_columns