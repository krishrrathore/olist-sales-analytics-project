-- ============================================================
-- 04_Advanced_SQL_Insights.sql
-- CTEs, window functions, cohort logic -- the deeper analysis.
-- ============================================================

USE olist;

-- 1. Cohort retention: of the customers who first bought in a given month,
-- what % came back and placed a second order later?
-- Excludes the Sep-Dec 2016 soft-launch period (order volume was in single digits).
WITH first_purchase AS (
    SELECT c.customer_unique_id, MIN(o.order_purchase_timestamp) AS first_order_date
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
),
cohort AS (
    SELECT DATE_FORMAT(first_order_date, '%Y-%m') AS cohort_month, customer_unique_id
    FROM first_purchase
    WHERE first_order_date >= '2017-01-01' AND first_order_date < '2018-09-01'
),
order_counts AS (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS orders
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT cohort.cohort_month, COUNT(*) AS cohort_size,
    SUM(CASE WHEN order_counts.orders > 1 THEN 1 ELSE 0 END) AS returned_customers,
    SUM(CASE WHEN order_counts.orders > 1 THEN 1 ELSE 0 END) * 100 / COUNT(*) AS return_rate_pct
FROM cohort
JOIN order_counts ON order_counts.customer_unique_id = cohort.customer_unique_id
GROUP BY cohort.cohort_month
ORDER BY cohort.cohort_month;


-- 2. Month-over-month revenue growth
WITH monthly AS (
    SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month, SUM(oi.price) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
        AND o.order_purchase_timestamp >= '2017-01-01' AND o.order_purchase_timestamp < '2018-09-01'
    GROUP BY month
)
SELECT month, revenue,
    LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
    (revenue - LAG(revenue) OVER (ORDER BY month)) * 100 / LAG(revenue) OVER (ORDER BY month) AS mom_growth_pct
FROM monthly
ORDER BY month;


-- 3. Top seller in each state (RANK partitioned by state)
WITH seller_state_revenue AS (
    SELECT s.seller_id, s.seller_state, SUM(oi.price) AS revenue,
        RANK() OVER (PARTITION BY s.seller_state ORDER BY SUM(oi.price) DESC) AS state_rank
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    JOIN sellers s ON s.seller_id = oi.seller_id
    WHERE o.order_status = 'delivered'
    GROUP BY s.seller_id, s.seller_state
)
SELECT seller_id, seller_state, revenue
FROM seller_state_revenue
WHERE state_rank = 1
ORDER BY revenue DESC
LIMIT 10;


-- 4. Do more installments correlate with a higher order value?
SELECT
    CASE
        WHEN payment_installments = 1 THEN '1'
        WHEN payment_installments BETWEEN 2 AND 4 THEN '2-4'
        WHEN payment_installments BETWEEN 5 AND 8 THEN '5-8'
        ELSE '9+'
    END AS installment_bucket,
    COUNT(*) AS payments,
    AVG(payment_value) AS avg_payment_value
FROM order_payments
WHERE payment_type = 'credit_card'
GROUP BY installment_bucket
ORDER BY avg_payment_value;


-- 5. Customer value segmentation -- High / Medium / Low spenders
WITH customer_spend AS (
    SELECT c.customer_unique_id, SUM(p.payment_value) AS total_spend
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    JOIN order_payments p ON p.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)
SELECT
    CASE
        WHEN total_spend >= 500 THEN 'High Value'
        WHEN total_spend >= 150 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS segment,
    COUNT(*) AS customers,
    SUM(total_spend) AS segment_revenue,
    SUM(total_spend) * 100 / SUM(SUM(total_spend)) OVER () AS pct_of_revenue
FROM customer_spend
GROUP BY segment
ORDER BY segment_revenue DESC;


-- 6. Which states get the slowest delivery service?
SELECT c.customer_state,
    AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)) AS avg_delivery_days,
    DENSE_RANK() OVER (ORDER BY AVG(DATEDIFF(o.order_delivered_customer_date, o.order_purchase_timestamp)) DESC) AS slowest_rank
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY avg_delivery_days DESC
LIMIT 10;


-- 7. Does a lower review score get answered faster by the support team?
SELECT review_score, AVG(DATEDIFF(review_answer_timestamp, review_creation_date)) AS avg_response_days
FROM order_reviews
WHERE review_answer_timestamp IS NOT NULL AND review_creation_date IS NOT NULL
GROUP BY review_score
ORDER BY review_score;
