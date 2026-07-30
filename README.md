# Olist E-commerce Fulfillment & Business Performance Analysis (SQL)

## Project Overview

SQL-only analysis of the Olist Brazilian e-commerce dataset, built to practice writing the kind of business SQL a real analyst role actually needs — not syntax demos. Nine raw CSVs loaded into MySQL, then 28 queries across four files answering questions a marketplace ops/growth team would ask.

## Business Problem

Olist is a Brazilian e-commerce marketplace that connects small sellers to major online sales channels. As a data analyst supporting the operations/growth team, the goal here is to answer the kind of questions a marketplace ops or business team actually asks:

- Where does the money come from, and is it growing?
- Is the delivery experience good enough, and does it affect customer satisfaction?
- Which sellers and categories are worth investing in, and which are dragging performance down?
- Who are the customers actually worth retaining?

This project uses SQL (MySQL 8.0) to answer those questions directly against the raw Olist dataset — no pre-cleaned or pre-aggregated files.

## Dataset

[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — real, anonymized order data from ~99,000 orders placed on the Olist marketplace between September 2016 and August 2018.

9 raw CSV files were loaded into a normalized MySQL schema (9 tables, ~1.45M total rows): `customers`, `orders`, `order_items`, `order_payments`, `order_reviews`, `products`, `sellers`, `category_translation`, `geolocation`.

## Objectives

1. Establish top-line business KPIs (revenue, orders, AOV, growth trend).
2. Evaluate delivery performance and its impact on customer satisfaction.
3. Understand customer behavior — repeat purchases, payment preferences, high-value customers.
4. Identify which product categories and sellers drive revenue, and where fulfillment risk sits.
5. Apply intermediate-to-advanced SQL (CTEs, window functions, cohort analysis) to surface insights a simple GROUP BY can't.

## Workflow

1. Load the 9 raw CSVs into MySQL as-is, no pre-cleaning in pandas/Excel first.
2. `00_schema.sql` sets up the tables and keys.
3. Top-line KPIs first (`01`), then customer/order behavior (`02`), then product/seller performance (`03`), then the CTE/window-function stuff (`04`) — roughly the order a real analysis would go: know the headline numbers before drilling into why they look that way.
4. Every query below was run against the loaded MySQL data and checked for sane, non-empty output before being kept.

## SQL Skills Used

`JOIN` (inner/left) · `GROUP BY` / `HAVING` · `CASE` · Subqueries · CTEs (`WITH`) · Window functions (`RANK`, `DENSE_RANK`, `LAG`, running totals via `SUM() OVER`) · Aggregate functions · Date functions (`DATEDIFF`, `DATE_FORMAT`, `DAYNAME`)

## Folder Structure

```
├── 00_schema.sql                        -- table definitions
├── 01_Business_KPIs.sql                 -- 6 queries: top-line numbers
├── 02_Customer_and_Order_Analysis.sql   -- 8 queries: delivery, cancellations, customer behavior
├── 03_Product_and_Seller_Analysis.sql   -- 7 queries: category & seller performance
├── 04_Advanced_SQL_Insights.sql         -- 7 queries: cohorts, growth trend, segmentation
└── README.md
```

28 queries total, across 4 files.

## Key Insights

*All numbers below come directly from running these queries against the dataset (revenue = sum of `order_items.price` on `delivered` orders, to avoid double-counting through the payments table, which has multiple rows per order for installments).*

- **Overall scale**: 96,478 delivered orders generated **R$13.22M** in revenue, at an average order value of **R$137**.
- **Growth**: after a slow 2016 launch period, monthly revenue grew fairly consistently through 2017, peaking around Nov 2017 (R$987K, likely Black Friday) and stabilizing around R$850K-970K/month through mid-2018.
- **Delivery matters a lot**: orders delivered on time average a **4.29** review score vs **2.57** for late orders — nearly a 2-point drop. Late deliveries are a direct driver of poor reviews, not a minor factor.
- **Delivery is generally slow**: average delivery time is **12.5 days** from purchase to doorstep. Northern/interior states (RR, AP, AM, AL, PA) take 20-29 days on average — more than double the fastest states — pointing at a logistics gap outside the Southeast.
- **Lost orders are rare but not negligible**: canceled/unavailable orders run **~1-3%** of monthly volume in most months, spiking briefly in early 2017.
- **Customer loyalty is weak**: only **2,801 of 93,358** delivered-order customers (about **3%**) placed more than one order. This is a single-purchase-heavy marketplace — retention is a real opportunity, not a solved problem.
- **Cart composition changes economics**: multi-item orders average **R$203** vs **R$130** for single-item orders, but freight cost more than doubles too (R$45 vs R$20) — bigger baskets help revenue but come with a real shipping cost trade-off.
- **Payment behavior**: credit card dominates (76,795 of ~103K payments, R$12.5M of revenue) with an average of **3.5 installments**. Boleto (bank slip) is the distant second payment method, always paid in full.
- **Revenue concentration**: the top 10 categories account for just over **62%** of total revenue, and health & beauty alone drives **9.3%** of all revenue — a single category worth protecting.
- **Seller concentration is heavy**: the top 10% of sellers generate **67%** of total revenue. The business is dependent on a small group of high-performing sellers.
- **Category satisfaction gap**: office furniture has the worst average review score (3.64) despite meaningful volume (1,244 orders) — a category worth investigating for quality or delivery issues.
- **Freight-heavy categories**: furniture and diaper/hygiene categories carry freight costs at 30-54% of item price — these are bulky/low-value items where shipping cost is disproportionately eating margin.

## Data Notes

- Revenue = `SUM(order_items.price)` on delivered orders only, not `payment_value` (which includes freight and can have multiple rows per order for installments).
- `customer_id` is per-order, not per-person — repeat purchase / top spender / segmentation queries use `customer_unique_id` instead.
- No explicit RTO field in this dataset — `canceled`/`unavailable` order status used as the closest proxy for lost orders.
- Trend and cohort queries start from Jan 2017, skipping the Sep–Dec 2016 soft-launch window (single-digit order counts some months, which blows up % growth figures).
- 8 delivered orders have a NULL `order_delivered_customer_date` — dropped naturally wherever delivery time is calculated.
- 610 products have no category name, and 2 category names have no English translation — handled with `COALESCE` back to the Portuguese name, or excluded where a clean label is needed for grouping.
- 775 orders have no `order_items` row and 1 has no payment row (mostly canceled/unavailable orders) — dropped naturally by the inner joins and `delivered` filter used throughout.
- Category translations come from `category_translation`, loaded from Olist's own `product_category_name_translation.csv`.

## Business Recommendations

1. **Fix delivery speed in underserved states** (RR, AP, AM, AL, PA) — a 2-3x delivery gap versus the Southeast is a clear satisfaction risk and likely churn driver in those regions.
2. **Build a retention play.** With only ~3% of customers returning, even a small increase in repeat purchase rate (email/loyalty nudge for the medium/high-value segment) would be high-leverage.
3. **Investigate office furniture quality/fulfillment** — it's the single worst-rated category with real volume behind it, worth a root-cause check.
4. **Reduce seller concentration risk.** With 67% of revenue from the top 10% of sellers, losing a handful of top sellers would meaningfully hurt revenue — worth a seller retention/support program for that tier.
5. **Reassess freight pricing for bulky categories** (furniture, diapers/hygiene) where shipping cost eats 30%+ of item price — this likely suppresses conversion on those categories.

## Future Improvements

- A companion Python notebook for the data cleaning/EDA side, so the repo shows the full path from raw CSV to insight, not just the SQL layer.
- A Power BI or Tableau dashboard on top of these queries for a visual summary a non-technical stakeholder could skim.
- Query performance work (`EXPLAIN`, indexing) if this ever needed to run on a much bigger version of the dataset.

---
*Portfolio project — dataset is Olist's public Brazilian e-commerce data, not a live business.*
