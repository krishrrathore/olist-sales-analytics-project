-- ============================================================
-- 02_Customer_and_Order_Analysis.sql
-- Delivery performance, cancellations, customer loyalty, payments.
-- ============================================================

USE olist;

-- 1. Does a late delivery actually hurt the review score?
SELECT
    CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date
        THEN 'Late' ELSE 'On Time' END AS delivery_status,
    COUNT(*) AS orders,
    AVG(r.review_score) AS avg_review_score
FROM orders o
JOIN order_reviews r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;


-- 2. % of orders delivered late, month by month
SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month,
    COUNT(*) AS delivered_orders,
    SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) AS late_orders,
    SUM(CASE WHEN order_delivered_customer_date > order_estimated_delivery_date THEN 1 ELSE 0 END) * 100 / COUNT(*) AS late_pct
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL
    AND order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'
GROUP BY month
ORDER BY month;


-- 3. Canceled / unavailable orders over time
-- Olist doesn't expose an explicit RTO (return-to-origin) flag, so canceled + unavailable
-- status is used here as the closest proxy for "lost" orders.
SELECT
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month,
    SUM(CASE WHEN order_status IN ('canceled','unavailable') THEN 1 ELSE 0 END) AS lost_orders,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN order_status IN ('canceled','unavailable') THEN 1 ELSE 0 END) * 100 / COUNT(*) AS lost_pct
FROM orders
WHERE order_purchase_timestamp >= '2017-01-01' AND order_purchase_timestamp < '2018-09-01'
GROUP BY month
ORDER BY month;


-- 4. Repeat customers vs one-time customers
-- customer_id changes per order in this dataset, customer_unique_id is the actual person.
SELECT CASE WHEN order_count > 1 THEN 'Repeat' ELSE 'One-time' END AS customer_type,
    COUNT(*) AS customers, SUM(order_count) AS total_orders
FROM (
    SELECT c.customer_unique_id, COUNT(DISTINCT o.order_id) AS order_count
    FROM customers c
    JOIN orders o ON o.customer_id = c.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
) x
GROUP BY customer_type;


-- 5. Payment method preference and revenue share
SELECT payment_type, COUNT(*) AS payments, SUM(payment_value) AS revenue,
    AVG(payment_installments) AS avg_installments
FROM order_payments
GROUP BY payment_type
ORDER BY revenue DESC;


-- 6. Top 10 customers by total spend
SELECT c.customer_unique_id, SUM(p.payment_value) AS total_spend,
    RANK() OVER (ORDER BY SUM(p.payment_value) DESC) AS spend_rank
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id
JOIN order_payments p ON p.order_id = o.order_id
GROUP BY c.customer_unique_id
ORDER BY total_spend DESC
LIMIT 10;


-- 7. Revenue by day of week -- when do people actually buy
SELECT DAYNAME(o.order_purchase_timestamp) AS weekday,
    COUNT(DISTINCT o.order_id) AS orders, SUM(oi.price) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY weekday
ORDER BY revenue DESC;


-- 8. Single-item vs multi-item orders -- do bigger baskets change the freight economics?
SELECT CASE WHEN item_count = 1 THEN 'Single-item' ELSE 'Multi-item' END AS order_type,
    COUNT(*) AS orders, AVG(order_value) AS avg_order_value, AVG(order_freight) AS avg_freight
FROM (
    SELECT o.order_id, COUNT(*) AS item_count, SUM(oi.price) AS order_value, SUM(oi.freight_value) AS order_freight
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY o.order_id
) x
GROUP BY order_type;
