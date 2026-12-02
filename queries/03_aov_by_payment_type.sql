-- Q3. Does average order value differ by payment method, and how do customers pay?
-- Each order is assigned the payment method of its first payment (payment_sequential = 1).
WITH order_value AS (
  SELECT p.order_id,
         MAX(CASE WHEN p.payment_sequential = 1 THEN p.payment_type END) AS payment_type,
         SUM(p.payment_value) AS value
  FROM payments p
  JOIN orders o ON o.order_id = p.order_id AND o.order_status = 'delivered'
  GROUP BY p.order_id
)
SELECT payment_type,
       COUNT(*)                                             AS orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)   AS share_of_orders_pct,
       ROUND(AVG(value), 2)                                 AS aov_brl
FROM order_value
WHERE payment_type IS NOT NULL
GROUP BY payment_type
ORDER BY orders DESC;
