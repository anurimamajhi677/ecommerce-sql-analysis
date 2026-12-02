-- Q1. Order funnel: how many orders get approved, shipped and delivered, and how many are lost?
WITH o AS (
  SELECT order_status,
         order_approved_at IS NOT NULL            AS approved,
         order_delivered_carrier_date IS NOT NULL AS shipped,
         order_delivered_customer_date IS NOT NULL AS delivered
  FROM orders
)
SELECT COUNT(*)                                         AS orders_placed,
       SUM(approved)                                    AS approved,
       SUM(shipped)                                     AS handed_to_carrier,
       SUM(delivered)                                   AS delivered,
       ROUND(100.0 * SUM(approved)  / COUNT(*), 1)      AS approved_pct,
       ROUND(100.0 * SUM(shipped)   / SUM(approved), 1) AS shipped_of_approved_pct,
       ROUND(100.0 * SUM(delivered) / SUM(shipped), 1)  AS delivered_of_shipped_pct,
       SUM(order_status IN ('canceled','unavailable'))  AS canceled_or_unavailable,
       ROUND(100.0 * SUM(order_status IN ('canceled','unavailable')) / COUNT(*), 2) AS lost_pct
FROM o;
