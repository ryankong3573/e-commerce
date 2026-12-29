WITH orders_delivered AS (
    SELECT * FROM {{ ref('stg_orders') }}
    WHERE ORDER_STATUS = 'delivered'
)
SELECT 
p.category_name AS product_category,
io.product_id AS product_id,
SUM(io.PRICE) AS total_revenue,
TO_CHAR(o.purchase_timestamp, 'YYYY-MM') AS period,
RANK() OVER (
    PARTITION BY TO_CHAR(o.purchase_timestamp, 'YYYY-MM') 
    ORDER BY SUM(io.PRICE) DESC
) AS product_rank

FROM {{ ref('stg_products') }} AS p
INNER JOIN {{ ref('stg_orders_items') }} AS io
    ON io.product_id = p.product_id
INNER JOIN orders_delivered AS o
    ON o.order_id = io.order_id

GROUP BY p.category_name, io.product_id, period
ORDER BY period, product_rank, total_revenue