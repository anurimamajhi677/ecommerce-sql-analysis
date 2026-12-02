# E-commerce Product Analytics in SQL (100,000 real orders)

SQL analysis of about 100,000 real orders from Olist, a Brazilian online marketplace (2016-2018). It answers the questions a product analyst at a consumer internet company asks every week: **are orders growing, what is the average order value, do customers come back, and what makes them unhappy?**

By Anurima Majhi.

> **Data:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), real anonymised orders released by Olist under CC BY-NC-SA 4.0. The data is not included in this repo; [`download_data.sh`](download_data.sh) fetches it.

## Findings at a glance
| Question | Key number | What it means for the product |
|---|---|---|
| How many orders are lost? | **1.2%** canceled or unavailable; 97% delivered | Fulfilment is not the main problem |
| Is the business growing? | Jan-Aug 2018 orders **2.4x** the same months of 2017; peak of 7,289 orders in Nov 2017 (Black Friday) | Strong growth, but see Q4 and Q5 for where it comes from |
| Average order value (AOV)? | About **BRL 160**, stable between 146 and 170 every month | Growth comes from more orders, not bigger baskets |
| How do customers pay? | Credit card **77%** of orders (AOV BRL 165), boleto 20% (BRL 144), voucher 1.6% (BRL 105) | Vouchers bring smaller baskets |
| Do customers come back? | Only **3.0%** of 93,358 customers ever order twice | Almost all growth is new customers: retention is the biggest opportunity |
| Cohort retention | Under **1%** of any monthly cohort orders again in a given later month; **1.4-2.3%** repeat within 6 months | No cohort retains well, so it is not a seasonal problem |
| Do late deliveries hurt ratings? | On time: **4.29** stars, 9% are 1-2 stars. Late by 1-3 days: **3.29**, **32%** are 1-2 stars. Late by 8+ days: **1.70**, **79%** | Even a small delay triples bad reviews. Keeping the delivery promise matters more than speed alone |

## Questions and queries
All results: [`results.md`](results.md)

| # | Question | Query | SQL used |
|---|---|---|---|
| 1 | Order funnel: approved, shipped, delivered, lost | [01_order_funnel.sql](queries/01_order_funnel.sql) | CTE, conditional `SUM` |
| 2 | Monthly orders, revenue and AOV | [02_monthly_orders_revenue_aov.sql](queries/02_monthly_orders_revenue_aov.sql) | CTE, `JOIN`, `GROUP BY` month |
| 3 | AOV and share of orders by payment method | [03_aov_by_payment_type.sql](queries/03_aov_by_payment_type.sql) | `CASE WHEN`, window function `SUM() OVER ()` |
| 4 | Repeat-purchase rate | [04_repeat_purchase_rate.sql](queries/04_repeat_purchase_rate.sql) | `COUNT(DISTINCT)`, customer-level CTE |
| 5 | Monthly cohort retention (month 1, 2, 3, 6) | [05_cohort_retention.sql](queries/05_cohort_retention.sql) | 3 chained CTEs, first-purchase month, month offset |
| 6 | Late delivery vs review score | [06_late_delivery_vs_reviews.sql](queries/06_late_delivery_vs_reviews.sql) | date maths with `julianday`, buckets, window function |

**One data trap I handled:** `customer_id` is new for every order, so counting it would show zero repeat customers. Repeat and cohort queries use `customer_unique_id`, which stays the same for a real person.

## Recommendations
1. **Make retention the top priority.** Growth is real but almost entirely new customers (3% repeat). Test a second-order trigger, for example a voucher or reminder 2-4 weeks after the first delivery, and measure 60-day repeat rate. Guardrail: AOV (vouchers bring smaller baskets).
2. **Protect the delivery promise.** Orders late by just 1-3 days get 32% bad reviews against 9% on time. Set more realistic delivery estimates, or notify customers early when an order will be late, and track the 1-2 star rate.
3. **Watch AOV, not just orders.** AOV is flat at about BRL 160, so bundles or free-delivery thresholds are a second growth lever once retention improves.

## Run it yourself
Needs only Python 3 (SQLite is built in).
```bash
bash download_data.sh
python3 load_data.py
python3 run_queries.py
```

Built with Claude Code.
