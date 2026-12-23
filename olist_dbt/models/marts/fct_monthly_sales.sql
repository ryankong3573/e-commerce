WITH delivered_orders AS (
    SELECT * FROM
    {{ref('stg_orders')}} WHERE
    order_status = 'delivered'
)
SELECT 
TO_CHAR(o.PURCHASE_TIMESTAMP, 'YYYY-MM') AS period,
SUM(io.PRICE) AS monthly_revenue,
COUNT(*) AS products_sold
FROM {{ref('stg_orders_items')}} AS io  
INNER JOIN delivered_orders AS o 
ON io.order_id=o.order_id
GROUP BY period
ORDER BY period