-- Q2. Monthly orders, revenue and average order value (AOV). Is the business growing, and is basket size changing?
-- Delivered orders only; Jan 2017 - Aug 2018 (the months with full data). Revenue = sum of payments, in BRL.
WITH order_value AS (
  SELECT order_id, SUM(payment_value) AS value
  FROM payments
  GROUP BY order_id
)
SELECT substr(o.order_purchase_timestamp, 1, 7) AS month,
       COUNT(*)                                 AS orders,
       ROUND(SUM(v.value))                      AS revenue_brl,
       ROUND(AVG(v.value), 2)                   AS aov_brl
FROM orders o
JOIN order_value v ON v.order_id = o.order_id
WHERE o.order_status = 'delivered'
  AND o.order_purchase_timestamp >= '2017-01-01'
  AND o.order_purchase_timestamp <  '2018-09-01'
GROUP BY month
ORDER BY month;
