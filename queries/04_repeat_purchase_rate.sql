-- Q4. What share of customers ever order a second time?
-- customer_id is new for every order, so real customers are identified by customer_unique_id.
WITH per_customer AS (
  SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS orders
  FROM orders o
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
  GROUP BY c.customer_unique_id
)
SELECT COUNT(*)                                          AS customers,
       SUM(orders >= 2)                                  AS repeat_customers,
       ROUND(100.0 * SUM(orders >= 2) / COUNT(*), 2)     AS repeat_rate_pct,
       ROUND(AVG(orders), 3)                             AS avg_orders_per_customer,
       MAX(orders)                                       AS max_orders_by_one_customer
FROM per_customer;
