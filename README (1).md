# Olist E-Commerce Performance Analysis — From Raw Data to Executive Dashboards

**A full analytics pipeline — Python data cleaning → SQL business analysis → Power BI dashboards — built on 96K+ real Brazilian marketplace orders.**

---

## The Business Problem

Olist is a Brazilian marketplace connecting ~3,000 small sellers to major online retail channels. The business generates **R$13.22M in revenue across 96,478 delivered orders**, but three numbers stood out as red flags in the raw data:

- Only **~3% of customers ever place a second order** — this is a single-purchase-heavy business with almost no measured retention.
- Orders delivered late receive an average review score of **2.57**, versus **4.29** for on-time orders — a statistically significant, nearly 2-point drop (point-biserial correlation, p < 0.05).
- Delivery to the northern/interior states (RR, AP, AM, AL, PA) takes **20–29 days on average** — more than double the fastest states.

The raw data alone couldn't answer *why* this was happening or *where* to intervene — it was spread across 9 disconnected CSV files with no consistent grain, no cleaned features, and no business framing. This project builds that path from raw transactional data to a decision-ready system.

---

## What This Project Does

The analysis moves through three layers, each building on the last:

| Layer                      | Tool            | What it answers                                                                           |
| -------------------------- | --------------- | ------------------------------------------------------------------------------------------ |
| **1. Data Cleaning & EDA** | Python (pandas) | Is the data trustworthy? What patterns exist before asking business questions?             |
| **2. Business Analysis**   | SQL (MySQL)     | What are the exact numbers behind revenue, delivery, sellers, and customers?               |
| **3. Decision Dashboards** | Power BI        | How does each stakeholder (executive / sales / ops) monitor this without writing a query?  |

### 1. Data Cleaning & EDA (`/python`)

- Loaded 9 raw CSVs (1,550,922 rows total), filtered 99,441 raw orders down to 96,478 delivered orders (dropping 2,963 non-delivered/cancelled), then joined to order-item grain (110,197 rows) — validating zero row duplication at each merge (order → order_items → products → reviews).
- Engineered delivery features: `late_deliveries`, `delivery_time_days`, `seller_processing_days`, `shipping_time_days`.
- Ran a **point-biserial correlation** between delivery lateness and review score — this isn't just a bar chart association, it's a tested hypothesis (p < 0.05).
- Identified the worst-performing sellers and categories by combining late-delivery rate with review score, not either metric alone: 2 of 804 sellers with ≥20 orders show both a >20% late-delivery rate and an average review below 3.0, and `office_furniture` surfaces as the lowest-rated category with real volume (avg review 3.52 across 1,254 orders — the lowest of any category with ≥50 orders).

### 2. SQL Business Analysis (`/sql`)

- 28 queries across 4 files, using CTEs, window functions (`RANK`, `LAG`, running totals), and correct-grain aggregation to avoid double-counting revenue through the multi-row payments table.
- Answers marketplace-ops-style questions: revenue growth trend, repeat customer rate, seller concentration, freight-cost-to-price ratio by category.

### 3. Power BI Dashboards (`/dashboards`)

Three dashboards, each built for a different stakeholder — not three views of the same chart:

- **Executive Overview** — single-screen business health snapshot for leadership.
- **Sales Performance** — revenue drivers (AOV by category, top sellers, seasonality) for the sales team.
- **Customer Experience & Delivery** — review scores, delivery delay by state, freight cost, for ops/CX teams.

---

## Key Insights

*All figures below are consistent across the SQL layer and the Power BI dashboards (revenue = `SUM(order_items.price)` on delivered orders only).*

1. **Growth**: monthly revenue grew from R$112K (Jan 2017) to a peak of R$988K (Nov 2017, likely Black Friday) — roughly an 8.8x increase over 11 months — before stabilizing at R$826K–978K/month through mid-2018 (Jan–Aug 2018).
2. **Delivery drives satisfaction, provably**: on-time orders average 4.29 stars vs 2.57 for late ones — and this relationship is statistically significant, not just a visual pattern.
3. **Retention is a real gap**: 3% repeat purchase rate across 93,358 customers with a delivered order.
4. **Delivery is regionally unequal**: RR, AP, AM, AL, PA take 2–3x longer than the fastest states — a logistics gap outside the Southeast.
5. **Revenue is concentrated**: the top 10% of sellers generate 67% of total revenue; the top 10 categories drive 62%+ of revenue, with health & beauty alone at 9.3%.
6. **Freight eats margin on specific categories**: furniture and hygiene/diaper categories carry freight costs at 30–54% of item price.
7. **Payment behavior**: credit card dominates (76,795 of ~103K payments, R$12.5M of revenue) at an average of 3.5 installments.

---

## Dashboards

### Executive Overview

[![Executive Overview](https://github.com/krishrrathore/olist-sales-analytics-project/raw/main/dashboards/dashboard_1_executive.png)](/krishrrathore/olist-sales-analytics-project/blob/main/dashboards/dashboard_1_executive.png)
*Single-screen view of revenue, orders, AOV, and delivery health for leadership.*

### Sales Performance

[![Sales Performance](https://github.com/krishrrathore/olist-sales-analytics-project/raw/main/dashboards/dashboard_2_sales.png)](/krishrrathore/olist-sales-analytics-project/blob/main/dashboards/dashboard_2_sales.png)
*Year-over-year revenue trend, AOV by category, top sellers, and the review-vs-revenue relationship.*

### Customer Experience & Delivery

[![Customer Experience](https://github.com/krishrrathore/olist-sales-analytics-project/raw/main/dashboards/dashboard_3_customer.png)](/krishrrathore/olist-sales-analytics-project/blob/main/dashboards/dashboard_3_customer.png)
*Review score distribution, delivery days by review score, freight cost by category, and state-level delivery performance.*

---

## Business Recommendations

1. **Fix delivery speed in underserved states** (RR, AP, AM, AL, PA). A 2–3x delivery gap versus the Southeast is a clear satisfaction risk and a likely churn driver in those regions.
2. **Build a retention play.** With only ~3% of customers returning, even a modest lift — say to 5% — would meaningfully grow repeat revenue without acquiring a single new customer. Start with a post-delivery loyalty nudge for medium/high-value first-time buyers.
3. **Investigate office furniture fulfillment and quality.** It's the lowest-rated category with real order volume behind it (avg review 3.52 across 1,254 orders — the lowest of any category with ≥50 orders) — worth a root-cause check, not just a delivery-speed fix.
4. **Reduce seller concentration risk.** With 67% of revenue from the top 10% of sellers, losing a handful of top performers would meaningfully hurt revenue. A seller retention/support program for that tier is worth the investment.
5. **Reassess freight pricing for bulky categories** (furniture, diapers/hygiene) where shipping cost consumes 30%+ of item price — this likely suppresses conversion in those categories specifically.

---

## Tech Stack

**Python**: pandas, numpy, matplotlib, scipy (statistical testing)
**SQL**: MySQL 8.0 — JOINs, CTEs, window functions, `CASE`, subqueries
**BI**: Power BI — DAX measures, cross-filtering, multi-page stakeholder-specific dashboards

## Repo Structure

```
├── README.md                          ← you are here
├── python/
│   ├── 01_Data_Understanding.ipynb    ← dataset structure, quality checks
│   └── 02_Data_Cleaning.ipynb         ← cleaning, feature engineering, EDA, statistical test
├── sql/
│   ├── 00_schema.sql
│   ├── 01_Business_KPIs.sql
│   ├── 02_Customer_and_Order_Analysis.sql
│   ├── 03_Product_and_Seller_Analysis.sql
│   ├── 04_Advanced_SQL_Insights.sql
│   └── README.md                      ← SQL-layer detail and methodology notes
└── dashboards/
    ├── dashboard_1_executive.png
    ├── dashboard_2_sales.png
    ├── dashboard_3_customer.png
    └── olist_dashboards.pbix
```

## Data Notes

- Revenue = `SUM(order_items.price)` on delivered orders only, not `payment_value` (which includes freight and has multiple rows per order for installments).
- `customer_id` is per-order, not per-person — repeat-purchase analysis uses `customer_unique_id`.
- 23 orders show a negative `shipping_time_days` (a later timestamp recorded before an earlier one) — a genuine source-data issue. These rows are kept rather than dropped, since excluding them would bias the sample toward "clean" carriers; they're flagged as a data-quality note instead.
- 610 products have no category name, and 2 category names have no English translation — handled with a fallback to the original Portuguese name.
- Trend and cohort queries start from Jan 2017, skipping the Sep–Dec 2016 soft-launch window (single-digit order counts some months distort % growth figures).

## Dataset

[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — anonymized real order data, September 2016–August 2018.

---

*Portfolio project — dataset is Olist's public Brazilian e-commerce data, not a live business.*
