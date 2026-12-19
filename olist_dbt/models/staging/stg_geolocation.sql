WITH cleaned_columns AS (
    SELECT 
    * EXCLUDE (GEOLOCATION_CITY),
    {{clean_text('GEOLOCATION_CITY')}} AS CITY
    FROM {{source("RAW_DATA","OLIST_GEOLOCATION_DATASET")}}
)
SELECT
*
FROM cleaned_columns