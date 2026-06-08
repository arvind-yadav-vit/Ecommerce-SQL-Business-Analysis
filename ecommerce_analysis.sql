-- =====================================
-- E-COMMERCE SQL BUSINESS ANALYSIS
-- Author: Arvind Yadav
-- Skills: SQL, JOIN, CTE, CASE WHEN,
-- Window Functions, Business Analysis
-- =====================================

USE ecommerce_analysis;

-- =====================================
-- 1. Total Revenue
-- =====================================

SELECT SUM(total_amount) AS total_revenue
FROM orders;


-- =====================================
-- 2. Top Selling Products
-- =====================================

SELECT 
    p.product_name,
    SUM(oi.sales) AS total_sales
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_sales DESC;


-- =====================================
-- 3. Revenue by Category
-- =====================================

SELECT 
    p.category,
    SUM(oi.sales) AS total_revenue
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;


-- =====================================
-- 4. Top Customers by Spending
-- =====================================

SELECT 
    c.customer_name,
    SUM(o.total_amount) AS total_spent
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_name
ORDER BY total_spent DESC;


-- =====================================
-- 5. Monthly Sales Trend
-- =====================================

SELECT 
    MONTH(order_date) AS month_number,
    SUM(total_amount) AS monthly_revenue
FROM orders
GROUP BY MONTH(order_date)
ORDER BY month_number;


-- =====================================
-- 6. Most Profitable Products
-- =====================================

SELECT 
    p.product_name,
    SUM(oi.profit) AS total_profit
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_profit DESC;


-- =====================================
-- 7. Product Ranking
-- Window Function (RANK)
-- =====================================

SELECT 
    p.product_name,
    SUM(oi.sales) AS total_sales,
    RANK() OVER (
        ORDER BY SUM(oi.sales) DESC
    ) AS sales_rank
FROM order_items oi
JOIN products p
ON oi.product_id = p.product_id
GROUP BY p.product_name;


-- =====================================
-- 8. Customer Segmentation
-- CASE WHEN
-- =====================================

SELECT 
    c.customer_name,
    SUM(o.total_amount) AS total_spent,
    CASE
        WHEN SUM(o.total_amount) >= 50000
        THEN 'High Value'

        WHEN SUM(o.total_amount) >= 10000
        THEN 'Medium Value'

        ELSE 'Low Value'
    END AS customer_segment
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_name
ORDER BY total_spent DESC;


-- =====================================
-- 9. Top Customer using CTE
-- =====================================

WITH customer_spending AS (
    SELECT 
        c.customer_name,
        SUM(o.total_amount) AS total_spent
    FROM customers c
    JOIN orders o
    ON c.customer_id = o.customer_id
    GROUP BY c.customer_name
)

SELECT *
FROM customer_spending
WHERE total_spent = (
    SELECT MAX(total_spent)
    FROM customer_spending
);


-- =====================================
-- 10. Payment Status Analysis
-- =====================================

SELECT 
    payment_status,
    COUNT(*) AS total_payments
FROM payments
GROUP BY payment_status;


-- =====================================
-- 11. Repeat Customers
-- =====================================

SELECT 
    c.customer_name,
    COUNT(o.order_id) AS total_orders
FROM customers c
JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_name
HAVING COUNT(o.order_id) > 1;


-- =====================================
-- 12. Monthly Revenue Growth %
-- Window Function (LAG)
-- =====================================

WITH monthly_sales AS (
    SELECT 
        MONTH(order_date) AS month_no,
        SUM(total_amount) AS revenue
    FROM orders
    GROUP BY MONTH(order_date)
)

SELECT 
    month_no,
    revenue,
    LAG(revenue)
    OVER (ORDER BY month_no)
    AS previous_month_revenue,

    ROUND(
        (
            revenue -
            LAG(revenue)
            OVER (ORDER BY month_no)
        )
        /
        LAG(revenue)
        OVER (ORDER BY month_no)
        * 100,
        2
    ) AS growth_percentage
FROM monthly_sales;