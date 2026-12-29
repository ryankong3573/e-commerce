WITH DAY_MARGIN AS(
SELECT
order_id,
customer_id,
DATEDIFF('day',estimated_delivery_date,delivered_customer_date) AS date_diff
FROM {{ref('stg_orders')}}
WHERE ORDER_STATUS='delivered' AND DELIVERED_CUSTOMER_DATE IS NOT NULL AND ESTIMATED_DELIVERY_DATE IS NOT NULL
)
SELECT 
CASE 
    WHEN date_diff <= 0 THEN 'on time'
    WHEN date_diff <=3 THEN '1-3 days'
    WHEN date_diff <= 5 THEN '4-5 days'
    WHEN date_diff <= 7 THEN '6-7 days'
    ELSE '>1 week'
END AS days_late,
COUNT(*) AS num_of_reviews,
CAST(AVG(REVIEW_SCORE) AS DEC(10,2)) AS average_score,
CAST((COUNT(CASE WHEN REVIEW_SCORE = 1 THEN 1 END)/COUNT(*))*100 AS DEC(10,2)) AS one_star_pct
FROM DAY_MARGIN AS d
INNER JOIN {{ref('stg_order_reviews')}} AS o
ON d.order_id = o.order_id
GROUP BY days_late
ORDER BY average_score
