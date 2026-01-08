-- Analytics Queries for FlexiMart Data Warehouse

USE fleximart_dw;


-- QUERY 1: Monthly Sales Drill-Down Analysis

SELECT 
    d.year,
    d.quarter,
    d.month_name,
    COUNT(DISTINCT f.sale_key) as total_transactions,
    SUM(f.quantity_sold) as total_quantity,
    SUM(f.total_amount) as total_sales,
    ROUND(AVG(f.total_amount), 2) as avg_transaction_value
FROM fact_sales f
JOIN dim_date d ON f.date_key = d.date_key
WHERE d.year = 2024
GROUP BY d.year, d.quarter, d.month, d.month_name
WITH ROLLUP
HAVING d.year IS NOT NULL  -- Remove grand total row
ORDER BY 
    d.year,
    CASE WHEN d.quarter IS NULL THEN 1 ELSE 0 END,
    d.quarter,
    CASE WHEN d.month IS NULL THEN 1 ELSE 0 END,
    d.month;


-- QUERY 2: Product Performance Analysis
-- Business Scenario: Top 10 products by revenue

WITH product_performance AS (
    SELECT 
        p.product_id,
        p.product_name,
        p.category,
        SUM(f.quantity_sold) as units_sold,
        SUM(f.total_amount) as revenue,
        ROUND(AVG(f.unit_price), 2) as avg_selling_price
    FROM fact_sales f
    JOIN dim_product p ON f.product_key = p.product_key
    GROUP BY p.product_key, p.product_id, p.product_name, p.category
),
total_revenue AS (
    SELECT SUM(revenue) as overall_total FROM product_performance
)
SELECT 
    pp.product_name,
    pp.category,
    pp.units_sold,
    pp.revenue,
    pp.avg_selling_price,
    ROUND((pp.revenue / tr.overall_total) * 100, 2) as revenue_percentage
FROM product_performance pp
CROSS JOIN total_revenue tr
ORDER BY pp.revenue DESC
LIMIT 10;


-- QUERY 3: Customer Segmentation Analysis
-- Business Scenario: Segment customers by spending

WITH customer_spending AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        c.city,
        c.customer_segment as original_segment,
        SUM(f.total_amount) as total_spent,
        COUNT(DISTINCT f.sale_key) as transaction_count
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_key = c.customer_key
    GROUP BY c.customer_key, c.customer_id, c.customer_name, c.city, c.customer_segment
),
segmented_customers AS (
    SELECT 
        CASE 
            WHEN total_spent > 100000 THEN 'Platinum'
            WHEN total_spent > 50000 THEN 'High Value'
            WHEN total_spent > 20000 THEN 'Medium Value'
            ELSE 'Low Value'
        END as value_segment,
        customer_id,
        customer_name,
        city,
        original_segment,
        total_spent,
        transaction_count,
        ROUND(total_spent / transaction_count, 2) as avg_order_value
    FROM customer_spending
)
SELECT 
    sc.value_segment,
    COUNT(DISTINCT sc.customer_id) as customer_count,
    SUM(sc.total_spent) as total_revenue,
    ROUND(AVG(sc.total_spent), 2) as avg_customer_value,
    ROUND(AVG(sc.transaction_count), 1) as avg_transactions,
    ROUND(AVG(sc.avg_order_value), 2) as avg_order_value
FROM segmented_customers sc
GROUP BY sc.value_segment
ORDER BY 
    CASE sc.value_segment
        WHEN 'Platinum' THEN 1
        WHEN 'High Value' THEN 2
        WHEN 'Medium Value' THEN 3
        WHEN 'Low Value' THEN 4
    END;

-- Query 4: Category Performance Analysis
SELECT 
    p.category,
    COUNT(DISTINCT f.sale_key) as transaction_count,
    SUM(f.quantity_sold) as total_units,
    SUM(f.total_amount) as total_revenue,
    ROUND(SUM(f.total_amount) / SUM(f.quantity_sold), 2) as avg_price_per_unit
FROM fact_sales f
JOIN dim_product p ON f.product_key = p.product_key
GROUP BY p.category
ORDER BY total_revenue DESC;

-- Query 5: Time Analysis (Weekday vs Weekend)
SELECT 
    CASE 
        WHEN d.is_weekend = TRUE THEN 'Weekend'
        ELSE 'Weekday'
    END as day_type,
    COUNT(DISTINCT f.sale_key) as transaction_count,
    SUM(f.total_amount) as total_revenue,
    ROUND(AVG(f.total_amount), 2) as avg_transaction_value,
    SUM(f.quantity_sold) as total_units_sold
FROM fact_sales f
JOIN dim_date d ON f.date_key = d.date_key
GROUP BY d.is_weekend
ORDER BY total_revenue DESC;

-- Query 6: City-wise Sales Distribution
SELECT 
    c.city,
    c.state,
    COUNT(DISTINCT f.customer_key) as customer_count,
    COUNT(DISTINCT f.sale_key) as transaction_count,
    SUM(f.total_amount) as total_revenue,
    ROUND(SUM(f.total_amount) / COUNT(DISTINCT f.customer_key), 2) as revenue_per_customer
FROM fact_sales f
JOIN dim_customer c ON f.customer_key = c.customer_key
GROUP BY c.city, c.state
ORDER BY total_revenue DESC;