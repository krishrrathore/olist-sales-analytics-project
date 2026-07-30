-- ============================================================
-- 03_Product_and_Seller_Analysis.sql
-- Which categories and sellers actually drive the business,
-- and where the fulfillment risk sits.
-- ============================================================

USE olist;

-- 1. Top 10 categories by revenue
SELECT COALESCE(ct.product_category_name_english, p.product_category_name) AS category,
    SUM(oi.price) AS revenue, COUNT(DISTINCT oi.order_id) AS orders
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN category_translation ct ON ct.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
ORDER BY revenue DESC
LIMIT 10;


-- 2. Categories with the worst average review score
-- min 30 orders so a category with 3 bad reviews doesn't skew the list
-- order_items and order_reviews both go many-to-one against orders, so joining them
-- straight to orders together double-counts review scores for multi-item orders.
-- Collapsing each to one row per order first avoids that.
WITH order_review AS (
    SELECT order_id, AVG(review_score) AS review_score
    FROM order_reviews
    GROUP BY order_id
),
order_category AS (
    SELECT DISTINCT oi.order_id, COALESCE(ct.product_category_name_english, p.product_category_name) AS category
    FROM order_items oi
    JOIN products p ON p.product_id = oi.product_id
    LEFT JOIN category_translation ct ON ct.product_category_name = p.product_category_name
    WHERE p.product_category_name IS NOT NULL AND p.product_category_name <> ''
)
SELECT oc.category, COUNT(DISTINCT o.order_id) AS orders, AVG(orv.review_score) AS avg_review_score
FROM orders o
JOIN order_category oc ON oc.order_id = o.order_id
JOIN order_review orv ON orv.order_id = o.order_id
WHERE o.order_status = 'delivered'
GROUP BY oc.category
HAVING COUNT(DISTINCT o.order_id) >= 30
ORDER BY avg_review_score ASC
LIMIT 10;


-- 3. Top 10 sellers by revenue
SELECT s.seller_id, s.seller_state, SUM(oi.price) AS revenue, COUNT(DISTINCT oi.order_id) AS orders
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN sellers s ON s.seller_id = oi.seller_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id, s.seller_state
ORDER BY revenue DESC
LIMIT 10;


-- 4. Seller concentration -- do the top 10% of sellers drive most of the revenue?
SELECT SUM(CASE WHEN seller_rank <= total_sellers * 0.1 THEN revenue ELSE 0 END) * 100 / SUM(revenue)
    AS top10pct_seller_revenue_share
FROM (
    SELECT s.seller_id, SUM(oi.price) AS revenue,
        RANK() OVER (ORDER BY SUM(oi.price) DESC) AS seller_rank,
        COUNT(*) OVER () AS total_sellers
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    JOIN sellers s ON s.seller_id = oi.seller_id
    WHERE o.order_status = 'delivered'
    GROUP BY s.seller_id
) x;


-- 5. Sellers who most often hand off to the carrier late (past their shipping_limit_date)
-- min 20 orders to filter out one-off noise
SELECT s.seller_id, s.seller_state, COUNT(*) AS orders,
    SUM(CASE WHEN oi.shipping_limit_date < o.order_delivered_carrier_date THEN 1 ELSE 0 END) AS late_handoffs,
    SUM(CASE WHEN oi.shipping_limit_date < o.order_delivered_carrier_date THEN 1 ELSE 0 END) * 100 / COUNT(*) AS late_pct
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN sellers s ON s.seller_id = oi.seller_id
WHERE o.order_status = 'delivered' AND o.order_delivered_carrier_date IS NOT NULL
GROUP BY s.seller_id, s.seller_state
HAVING COUNT(*) >= 20
ORDER BY late_pct DESC
LIMIT 10;


-- 6. Categories where freight eats the biggest chunk of the item price
SELECT COALESCE(ct.product_category_name_english, p.product_category_name) AS category,
    AVG(oi.freight_value) AS avg_freight, AVG(oi.price) AS avg_price,
    AVG(oi.freight_value) * 100 / AVG(oi.price) AS freight_pct_of_price
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
JOIN products p ON p.product_id = oi.product_id
LEFT JOIN category_translation ct ON ct.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category
HAVING COUNT(*) >= 30
ORDER BY freight_pct_of_price DESC
LIMIT 10;


-- 7. Running total of revenue by category -- shows how concentrated revenue is (Pareto check)
SELECT category, revenue,
    SUM(revenue) OVER (ORDER BY revenue DESC) AS running_total,
    SUM(revenue) OVER (ORDER BY revenue DESC) * 100 / SUM(revenue) OVER () AS running_pct
FROM (
    SELECT COALESCE(ct.product_category_name_english, p.product_category_name) AS category, SUM(oi.price) AS revenue
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    JOIN products p ON p.product_id = oi.product_id
    LEFT JOIN category_translation ct ON ct.product_category_name = p.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY category
) x
ORDER BY revenue DESC
LIMIT 15;

