-- Q5. Monthly cohort retention: of customers who first bought in a month, what % bought again 1, 2, 3 and 6 months later?
-- Cohorts Jan 2017 - Feb 2018, so every cohort has at least 6 months of follow-up data.
WITH cust_orders AS (
  SELECT c.customer_unique_id AS cust,
         date(substr(o.order_purchase_timestamp, 1, 7) || '-01') AS order_month
  FROM orders o
  JOIN customers c ON c.customer_id = o.customer_id
  WHERE o.order_status = 'delivered'
),
first_month AS (
  SELECT cust, MIN(order_month) AS cohort FROM cust_orders GROUP BY cust
),
activity AS (
  SELECT DISTINCT f.cohort, co.cust,
         (CAST(strftime('%Y', co.order_month) AS INT) - CAST(strftime('%Y', f.cohort) AS INT)) * 12
       + (CAST(strftime('%m', co.order_month) AS INT) - CAST(strftime('%m', f.cohort) AS INT)) AS month_offset
  FROM cust_orders co
  JOIN first_month f ON f.cust = co.cust
)
SELECT substr(cohort, 1, 7) AS cohort,
       COUNT(DISTINCT CASE WHEN month_offset = 0 THEN cust END) AS new_customers,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_offset = 1 THEN cust END)
                   / COUNT(DISTINCT CASE WHEN month_offset = 0 THEN cust END), 2) AS m1_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_offset = 2 THEN cust END)
                   / COUNT(DISTINCT CASE WHEN month_offset = 0 THEN cust END), 2) AS m2_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_offset = 3 THEN cust END)
                   / COUNT(DISTINCT CASE WHEN month_offset = 0 THEN cust END), 2) AS m3_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_offset = 6 THEN cust END)
                   / COUNT(DISTINCT CASE WHEN month_offset = 0 THEN cust END), 2) AS m6_pct,
       ROUND(100.0 * COUNT(DISTINCT CASE WHEN month_offset BETWEEN 1 AND 6 THEN cust END)
                   / COUNT(DISTINCT CASE WHEN month_offset = 0 THEN cust END), 2) AS any_repeat_within_6m_pct
FROM activity
WHERE cohort BETWEEN '2017-01-01' AND '2018-02-01'
GROUP BY cohort
ORDER BY cohort;
