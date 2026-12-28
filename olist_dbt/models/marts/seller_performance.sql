WITH reviews AS (
    SELECT order_id, AVG(review_score) AS review_score
    FROM {{ ref('stg_order_reviews') }}
    GROUP BY order_id
),
delivered_items AS (
    SELECT
        io.seller_id, o.order_id, io.price, r.review_score,
        o.estimated_delivery_date, o.delivered_customer_date
    FROM {{ ref('stg_orders') }} AS o
    INNER JOIN {{ ref('stg_orders_items') }} AS io
        ON o.order_id = io.order_id
    LEFT JOIN reviews AS r
        ON r.order_id = o.order_id
    WHERE o.order_status = 'delivered'
)
SELECT
    seller_id,
    SUM(price) AS revenue,
    ROUND(AVG(review_score), 2) AS average_review,
    COUNT(DISTINCT order_id) AS orders,
    COUNT(DISTINCT CASE WHEN delivered_customer_date <= estimated_delivery_date
                        THEN order_id END) AS orders_on_time,
    ROUND(orders_on_time / NULLIF(orders, 0) * 100, 2) AS on_time_rate
FROM delivered_items
GROUP BY seller_id
ORDER BY revenue DESC