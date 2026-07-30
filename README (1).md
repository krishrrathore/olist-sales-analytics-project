# Olist E-Commerce Performance Analysis
### Turning 1.5M rows of raw Brazilian marketplace data into an executive decision system

**Python (cleaning + hypothesis testing) → SQL (28 business queries) → Power BI (3 stakeholder dashboards)**
Built on 96,478 real delivered orders worth **R$13.22M** in revenue.

[![Python](https://img.shields.io/badge/Python-pandas%20%7C%20numpy%20%7C%20scipy-blue)]()
[![SQL](https://img.shields.io/badge/SQL-MySQL%208.0-orange)]()
[![Power BI](https://img.shields.io/badge/Power%20BI-DAX%20%7C%20Dashboards-yellow)]()
[![Dataset](https://img.shields.io/badge/Rows-1.5M%2B-green)]()

---

## Why This Project Exists

Most portfolio projects show a chart and a conclusion. This one is built to survive the question a hiring manager actually asks: **"So what did you tell the business to do?"**

Three numbers in the raw data justified a real investigation:

| Signal | Number | So what? |
|---|---|---|
| Repeat purchase rate | **~3%** of customers order twice | Retention is nearly non-existent — a growth risk |
| Late delivery → review score | **4.29 → 2.57** (statistically significant, p < 0.05) | Delivery speed *causes* dissatisfaction, not just correlates with it |
| Delivery time, worst states (RR, AP, AM, AL, PA) | **20–29 days** | 2–3x slower than the fastest states — a logistics blind spot |

The raw data couldn't answer *why* or *where to act* — it was 9 disconnected CSVs (1,550,922 rows), no consistent grain, no business framing. This project builds the full path from that mess to a decision-ready system.

---

## What I Actually Did

| Layer | Tool | Deliverable |
|---|---|---|
| **1. Data Cleaning & EDA** | Python (pandas, scipy) | Validated, feature-engineered dataset + statistical test |
| **2. Business Analysis** | SQL (MySQL 8.0) | 28 queries answering revenue, retention, seller, delivery questions |
| **3. Decision Dashboards** | Power BI | 3 stakeholder-specific dashboards (Exec / Sales / CX) |

### 1. Data Cleaning & EDA (`/python`)
- Loaded **9 raw CSVs (1,550,922 rows)**; filtered 99,441 raw orders → **96,478 delivered orders** (dropped 2,963 non-delivered/cancelled); joined to order-item grain (110,197 rows) — **validated zero row duplication at every merge** (order → order_items → products → reviews). *This step alone caught and fixed a merge bug that had previously inflated row counts by 58%.*
- Engineered delivery features: `late_deliveries`, `delivery_time_days`, `seller_processing_days`, `shipping_time_days`.
- Ran a **point-biserial correlation** between delivery lateness and review score — a tested hypothesis (p < 0.05), not a bar chart guess.
- Cross-referenced late-delivery rate **and** review score together (not either metric alone) to flag the worst sellers and categories: 2 of 804 sellers with ≥20 orders show both >20% late-delivery rate and avg review below 3.0; `office_furniture` surfaces as the lowest-rated category with real volume (3.52 avg across 1,254 orders).

### 2. SQL Business Analysis (`/sql`)
- **28 queries across 4 files** — CTEs, window functions (`RANK`, `LAG`, running totals), correct-grain aggregation to avoid double-counting revenue through the multi-row payments table.
- Answers marketplace-ops questions: revenue growth trend, repeat customer rate, seller concentration, freight-cost-to-price ratio by category.

### 3. Power BI Dashboards (`/dashboards`)
Three dashboards, each built for a **different decision-maker** — not three views of the same chart:
- **Executive Overview** — single-screen business health snapshot.
- **Sales Performance** — AOV by category, top sellers, seasonality, for the sales team.
- **Customer Experience & Delivery** — review scores, delivery delay by state, freight cost, for ops/CX.

---

## Key Insights (SQL layer and Power BI dashboards cross-validated)

1. **Growth**: monthly revenue grew from R$112K (Jan 2017) to a peak of R$988K (Nov 2017) — **~8.8x in 11 months** — stabilizing at R$826K–978K/month through mid-2018.
2. **Delivery drives satisfaction, provably**: 4.29★ on-time vs 2.57★ late — statistically significant, not a visual pattern.
3. **Retention is a real gap**: 3% repeat rate across 93,358 unique customers.
4. **Delivery is regionally unequal**: RR/AP/AM/AL/PA take 2–3x longer than the fastest states.
5. **Revenue is concentrated**: top 10% of sellers = **67%** of revenue; top 10 categories = **62%+** (health & beauty alone: 9.3%).
6. **Freight eats margin**: furniture and hygiene/diaper categories carry freight at **30–54%** of item price.
7. **Payment behavior**: credit card dominates (76,795 of ~103K payments, R$12.5M), avg 3.5 installments.

---

## Business Recommendations

1. **Fix delivery speed in RR, AP, AM, AL, PA** — a 2–3x gap vs. the Southeast is a clear satisfaction and churn risk.
2. **Build a retention play** — lifting repeat rate from 3% to even 5% grows revenue without a single new customer acquired. Start with a post-delivery loyalty nudge for medium/high-value first-time buyers.
3. **Investigate office furniture fulfillment and quality** — lowest-rated category with real volume (1,254 orders) — worth a root-cause check, not just a delivery fix.
4. **Reduce seller concentration risk** — 67% of revenue sits with 10% of sellers; a retention/support program for that tier is worth the investment.
5. **Reassess freight pricing for bulky categories** — 30%+ shipping-to-price ratio likely suppresses conversion specifically there.

---

## Dashboards

### Executive Overview
[![Executive Overview](https://github.com/krishrrathore/olist-sales-analytics-project/raw/main/dashboards/dashboard_1_executive.png)](https://github.com/krishrrathore/olist-sales-analytics-project/blob/main/dashboards/dashboard_1_executive.png)
*Revenue, orders, AOV, and delivery health — one screen for leadership.*

### Sales Performance
[![Sales Performance](https://github.com/krishrrathore/olist-sales-analytics-project/raw/main/dashboards/dashboard_2_sales.png)](https://github.com/krishrrathore/olist-sales-analytics-project/blob/main/dashboards/dashboard_2_sales.png)
*YoY revenue trend, AOV by category, top sellers, review-vs-revenue relationship.*

### Customer Experience & Delivery
[![Customer Experience](https://github.com/krishrrathore/olist-sales-analytics-project/raw/main/dashboards/dashboard_3_customer.png)](https://github.com/krishrrathore/olist-sales-analytics-project/blob/main/dashboards/dashboard_3_customer.png)
*Review score distribution, delivery days by review score, freight by category, state-level delivery performance.*

---

## Tech Stack

**Python**: pandas, numpy, matplotlib, scipy (statistical testing)
**SQL**: MySQL 8.0 — JOINs, CTEs, window functions, `CASE`, subqueries
**BI**: Power BI — DAX measures, cross-filtering, multi-page stakeholder dashboards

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

## Data Notes (honesty > polish)

- Revenue = `SUM(order_items.price)` on delivered orders only — **not** `payment_value` (includes freight, multi-row per order for installments).
- `customer_id` is per-order, not per-person — repeat-purchase analysis uses `customer_unique_id`.
- 23 orders show a negative `shipping_time_days` (source-data timestamp error). Kept, not dropped — excluding them would bias the sample toward "clean" carriers. Flagged as a data-quality note instead.
- 610 products have no category name; 2 category names have no English translation — handled with a fallback to the original Portuguese name.
- Trend/cohort queries start from Jan 2017, skipping the Sep–Dec 2016 soft-launch window (single-digit order counts distort % growth).

## Dataset

[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — anonymized real order data, September 2016–August 2018.

---

## About Me

I'm a B.Com graduate (Delhi University) and a certified Data Analyst, applying for Data Analyst / MIS Executive roles. This project reflects how I approach analytics: validate the data before trusting it, test claims statistically instead of eyeballing them, and end every layer of analysis with a decision a business would actually act on.

**GitHub**: [github.com/krishrrathore](https://github.com/krishrrathore) · **LinkedIn**: [linkedin.com/in/krishrrathore1606](https://linkedin.com/in/krishrrathore1606)

*Portfolio project — dataset is Olist's public Brazilian e-commerce data, not a live business.*
