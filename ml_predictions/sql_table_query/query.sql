WITH ORDERS AS (
    SELECT
    *
    FROM ECOMMERCE.ANALYTICS.STG_ORDERS 
    WHERE DELIVERED_CARRIER_DATE IS NOT NULL AND ESTIMATED_DELIVERY_DATE IS NOT NULL AND DELIVERED_CUSTOMER_DATE IS NOT NULL
    AND ORDER_STATUS='delivered' AND DELIVERED_CARRIER_DATE <= ESTIMATED_DELIVERY_DATE
),
SELLERS AS (
    SELECT
    s.SELLER_ID,
    s.SELLER_STATE,
    s.SELLER_CITY,
    s.SELLER_ZIP_CODE_PREFIX,
    o.lat as seller_lat,
    o.lon as seller_lon,
    FROM ECOMMERCE.ANALYTICS.STG_SELLERS AS S
    LEFT JOIN ECOMMERCE.ANALYTICS.STG_GEOLOCATION AS O
    ON o.zip_code_prefix = s.seller_zip_code_prefix
),
CUSTOMERS AS (
    SELECT
    c.customer_id,
    c.customer_state,
    c.customer_city,
    c.customer_zip_code_prefix,
    o.lat as customer_lat,
    o.lon as customer_lon,
    FROM ECOMMERCE.ANALYTICS.STG_CUSTOMER as c
    LEFT JOIN ECOMMERCE.ANALYTICS.STG_GEOLOCATION AS o
    ON o.zip_code_prefix = c.customer_zip_code_prefix
),
PRODUCTS AS (
    SELECT
    PRODUCT_ID,
    PRODUCT_WEIGHT_G,
    CATEGORY_NAME
    FROM ECOMMERCE.ANALYTICS.STG_PRODUCTS
),
ITEMS AS (
    SELECT
        oi.product_id,
        oi.order_id,
        oi.seller_id,
        SUM(p.product_weight_g) OVER (PARTITION BY oi.order_id) AS total_weight_g
    FROM ECOMMERCE.ANALYTICS.STG_ORDERS_ITEMS AS oi
    LEFT JOIN PRODUCTS AS p
        ON oi.product_id = p.product_id
    QUALIFY ROW_NUMBER() OVER (
        PARTITION BY oi.order_id
        ORDER BY oi.order_item_id 
    ) = 1
)
SELECT
    o.ORDER_ID,
    oi.SELLER_ID,
    s.SELLER_STATE,
    s.SELLER_CITY,
    s.SELLER_ZIP_CODE_PREFIX,
    s.seller_lat,
    s.seller_lon,
    c.customer_state,
    c.customer_city,
    c.customer_zip_code_prefix,
    c.customer_lat,
    c.customer_lon,
    CAST(HAVERSINE(c.customer_lat,c.customer_lon,s.seller_lat,s.seller_lon) AS DEC(10,2)) AS haversine_distance,
    oi.PRODUCT_ID,
    p.CATEGORY_NAME,
    oi.total_weight_g,
    o.purchase_timestamp,
    o.APPROVED_TIME,
    o.DELIVERED_CARRIER_DATE,
    o.DELIVERED_CUSTOMER_DATE,
    o.ESTIMATED_DELIVERY_DATE,
    CASE WHEN o.ESTIMATED_DELIVERY_DATE > o.delivered_customer_date
    THEN 1 ELSE 0
    END AS IS_LATE
FROM ORDERS AS o 
INNER JOIN ITEMS AS oi
ON o.order_id = oi.order_id
INNER JOIN SELLERS AS s
ON oi.seller_id = s.seller_id
INNER JOIN CUSTOMERS as c
on o.customer_id = c.customer_id
INNER JOIN products AS p
on oi.product_id = p.product_id