-- ============================================================
-- 01_Business_KPIs.sql
-- Olist E-commerce Analysis
-- High-level numbers a manager would want on day one.
-- Revenue = SUM(order_items.price) on delivered orders only.
-- Freight is tracked separately so it never gets double-counted into revenue.
-- ============================================================

USE olist;

-- 1. Overall snapshot: orders, customers, revenue, AOV
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    SUM(oi.price) AS total_revenue,
    SUM(oi.price) / COUNT(DISTINCT o.order_id) AS avg_order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';


-- 2. Monthly revenue trend
-- Note: dataset has a soft-launch period (Sep-Dec 2016) with almost no orders,
-- so the trend starts from Jan 2017 where volume becomes meaningful.
SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
    SUM(oi.price) AS revenue,
    COUNT(DISTINCT o.order_id) AS orders
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp < '2018-09-01'
GROUP BY month
ORDER BY month;


-- 3. Order status breakdown -- how much of total volume never converts to a sale
SELECT order_status, COUNT(*) AS orders,
    COUNT(*) * 100 / (SELECT COUNT(*) FROM orders) AS pct_of_total
FROM orders
GROUP BY order_status
ORDER BY orders DESC;


-- 4. Revenue by state, top 10
SELECT c.customer_state, SUM(oi.price) AS revenue, COUNT(DISTINCT o.order_id) AS orders
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN customers c ON c.customer_id = o.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY revenue DESC
LIMIT 10;


-- 5. Freight cost as a % of item price -- how much of what customers pay is just shipping
SELECT
    SUM(oi.freight_value) AS total_freight,
    SUM(oi.price) AS total_price,
    SUM(oi.freight_value) * 100 / SUM(oi.price) AS freight_pct_of_price
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'delivered';


-- 6. Average delivery time (purchase to customer's door)
SELECT AVG(DATEDIFF(order_delivered_customer_date, order_purchase_timestamp)) AS avg_delivery_days
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;
