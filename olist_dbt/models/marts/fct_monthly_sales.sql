WITH delivered_orders AS (
    SELECT * FROM
    {{ref('stg_orders')}} WHERE
    order_status = 'delivered'
)
SELECT 
TO_CHAR(o.PURCHASE_TIMESTAMP, 'YYYY-MM') AS period,
c.CUSTOMER_STATE as state,
SUM(io.PRICE) AS monthly_revenue,
COUNT(*) AS products_sold

FROM {{ref('stg_orders_items')}} AS io  
INNER JOIN delivered_orders AS o 
ON io.order_id=o.order_id
INNER JOIN {{ref('stg_customer')}} AS c
ON o.customer_id = c.customer_id
GROUP BY period, c.customer_state
ORDER BY period, monthly_revenue DESC
LIMIT 10