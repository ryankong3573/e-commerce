WITH delivered_orders AS (
    SELECT 
    io.seller_id, o.order_id, o.customer_id, io.price, r.review_score
    from {{ref('stg_orders')}} AS o
    inner join {{ref('stg_orders_items')}} as io
    ON o.order_id = io.order_id
    inner join {{ref('stg_order_reviews')}} as r
    ON r.order_id = io.order_id
    WHERE ORDER_STATUS = 'delivered'
)
SELECT 
    seller_id, SUM(price) AS revenue, CAST(AVG(review_score) AS DEC(10,2)) AS average_review
FROM delivered_orders
GROUP BY seller_id
ORDER BY REVENUE DESC
LIMIT 10