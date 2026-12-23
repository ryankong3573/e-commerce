WITH cleaned_columns AS (
    SELECT 
    lpad(GEOLOCATION_ZIP_CODE_PREFIX::varchar, 5, '0') AS ZIP_CODE_PREFIX,
    GEOLOCATION_LAT AS LAT,
    GEOLOCATION_LNG AS LON,
    GEOLOCATION_STATE AS "STATE",
    {{clean_city('GEOLOCATION_CITY')}} AS CITY
    FROM {{source("RAW_DATA","OLIST_GEOLOCATION_DATASET")}}
)
SELECT DISTINCT --Remove duplicate (lat,lon) rows
*
FROM cleaned_columns