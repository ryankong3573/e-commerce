CREATE OR REPLACE TABLE ML AS
WITH ORDERS AS (
    SELECT * EXCLUDE(APPROVED_TIME),
    COALESCE(APPROVED_TIME, PURCHASE_TIMESTAMP) AS APPROVED_TIME,
    FROM ECOMMERCE.ANALYTICS.STG_ORDERS
    WHERE DELIVERED_CARRIER_DATE IS NOT NULL
        AND ESTIMATED_DELIVERY_DATE IS NOT NULL
        AND DELIVERED_CUSTOMER_DATE IS NOT NULL
        AND ORDER_STATUS = 'delivered'
        AND DELIVERED_CARRIER_DATE <= ESTIMATED_DELIVERY_DATE
),
CITY_GEO AS (
    SELECT
        state,
        city,
        MEDIAN(lat) AS city_lat,
        MEDIAN(lon) AS city_lon
    FROM ECOMMERCE.ANALYTICS.STG_GEOLOCATION
    GROUP BY state, city
),
SELLERS AS (
    SELECT
        s.seller_id,
        s.seller_state,
        s.seller_city,
        s.seller_zip_code_prefix,
        COALESCE(o.lat, cg.city_lat) AS seller_lat,
        COALESCE(o.lon, cg.city_lon) AS seller_lon
    FROM ECOMMERCE.ANALYTICS.STG_SELLERS AS s
    LEFT JOIN ECOMMERCE.ANALYTICS.STG_GEOLOCATION AS o
        ON o.zip_code_prefix = s.seller_zip_code_prefix
    LEFT JOIN CITY_GEO AS cg
        ON cg.city = s.seller_city
        AND cg.state = s.seller_state
),
CUSTOMERS AS (
    SELECT
        c.customer_id,
        c.customer_state,
        c.customer_city,
        c.customer_zip_code_prefix,
        COALESCE(o.lat, cg.city_lat) AS customer_lat,
        COALESCE(o.lon, cg.city_lon) AS customer_lon
    FROM ECOMMERCE.ANALYTICS.STG_CUSTOMER AS c
    LEFT JOIN ECOMMERCE.ANALYTICS.STG_GEOLOCATION AS o
        ON o.zip_code_prefix = c.customer_zip_code_prefix
    LEFT JOIN CITY_GEO AS cg
        ON cg.city = c.customer_city
        AND cg.state = c.customer_state
),
PRODUCTS AS (
    SELECT
        product_id,
        product_weight_g,
        category_name,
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
    AND total_weight_g IS NOT NULL
)
SELECT
    o.order_id,
    oi.seller_id,
    s.seller_state,
    s.seller_city,
    s.seller_zip_code_prefix,
    s.seller_lat,
    s.seller_lon,
    c.customer_state,
    c.customer_city,
    c.customer_zip_code_prefix,
    c.customer_lat,
    c.customer_lon,
    CAST(HAVERSINE(c.customer_lat, c.customer_lon, s.seller_lat, s.seller_lon) AS DEC(10,2)) AS haversine_distance,
    oi.product_id,
    p.category_name,
    oi.total_weight_g,
    o.purchase_timestamp,
    o.approved_time,
    o.delivered_carrier_date,
    o.delivered_customer_date,
    o.estimated_delivery_date,
    CASE WHEN o.delivered_customer_date > o.estimated_delivery_date
        THEN 1 ELSE 0
    END AS is_late
FROM ORDERS AS o
INNER JOIN ITEMS AS oi
    ON o.order_id = oi.order_id
INNER JOIN SELLERS AS s
    ON oi.seller_id = s.seller_id
INNER JOIN CUSTOMERS AS c
    ON o.customer_id = c.customer_id
INNER JOIN PRODUCTS AS p
    ON oi.product_id = p.product_id;