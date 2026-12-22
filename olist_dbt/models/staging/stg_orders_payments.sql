WITH standardised_columns AS (
    SELECT 
    ORDER_ID,
    PAYMENT_SEQUENTIAL,
    nullif(payment_type, 'not_defined') AS PAYMENT_TYPE,
    PAYMENT_INSTALLMENTS,
    PAYMENT_VALUE,
    FROM {{source("RAW_DATA","OLIST_ORDER_PAYMENTS_DATASET")}}
)
SELECT * FROM standardised_columns