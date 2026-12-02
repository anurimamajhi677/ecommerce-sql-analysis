-- Q6. Do late deliveries hurt customer ratings? Delivered orders with a review, by how late they arrived vs the promised date.
WITH d AS (
  SELECT o.order_id,
         julianday(date(o.order_delivered_customer_date)) - julianday(date(o.order_estimated_delivery_date)) AS days_vs_promise,  -- whole calendar days
         r.review_score
  FROM orders o
  JOIN (SELECT order_id, AVG(review_score) AS review_score FROM reviews GROUP BY order_id) r
    ON r.order_id = o.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
)
SELECT CASE WHEN days_vs_promise <= 0 THEN '1. on time or early'
            WHEN days_vs_promise <= 3 THEN '2. late by 1-3 days'
            WHEN days_vs_promise <= 7 THEN '3. late by 4-7 days'
            ELSE                           '4. late by 8+ days' END AS delivery,
       COUNT(*)                                                 AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)       AS share_pct,
       ROUND(AVG(review_score), 2)                              AS avg_review,
       ROUND(100.0 * AVG(review_score <= 2), 1)                 AS one_or_two_star_pct
FROM d
GROUP BY delivery
ORDER BY delivery;
