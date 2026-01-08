-- Sample Data for Data Warehouse - Meets minimum requirements

USE fleximart_dw;

DELETE FROM fact_sales;
DELETE FROM dim_customer;
DELETE FROM dim_product;
DELETE FROM dim_date;

-- ============================================
-- 1. DIM_DATE: 30 dates (January-February 2024)
-- ============================================
INSERT INTO dim_date (date_key, full_date, day_of_week, day_of_month, month, month_name, quarter, year, is_weekend) VALUES
-- January 2024 (16 days)
(20240101, '2024-01-01', 'Monday', 1, 1, 'January', 'Q1', 2024, FALSE),
(20240102, '2024-01-02', 'Tuesday', 2, 1, 'January', 'Q1', 2024, FALSE),
(20240103, '2024-01-03', 'Wednesday', 3, 1, 'January', 'Q1', 2024, FALSE),
(20240104, '2024-01-04', 'Thursday', 4, 1, 'January', 'Q1', 2024, FALSE),
(20240105, '2024-01-05', 'Friday', 5, 1, 'January', 'Q1', 2024, FALSE),
(20240106, '2024-01-06', 'Saturday', 6, 1, 'January', 'Q1', 2024, TRUE),
(20240107, '2024-01-07', 'Sunday', 7, 1, 'January', 'Q1', 2024, TRUE),
(20240108, '2024-01-08', 'Monday', 8, 1, 'January', 'Q1', 2024, FALSE),
(20240109, '2024-01-09', 'Tuesday', 9, 1, 'January', 'Q1', 2024, FALSE),
(20240110, '2024-01-10', 'Wednesday', 10, 1, 'January', 'Q1', 2024, FALSE),
(20240111, '2024-01-11', 'Thursday', 11, 1, 'January', 'Q1', 2024, FALSE),
(20240112, '2024-01-12', 'Friday', 12, 1, 'January', 'Q1', 2024, FALSE),
(20240113, '2024-01-13', 'Saturday', 13, 1, 'January', 'Q1', 2024, TRUE),
(20240114, '2024-01-14', 'Sunday', 14, 1, 'January', 'Q1', 2024, TRUE),
(20240115, '2024-01-15', 'Monday', 15, 1, 'January', 'Q1', 2024, FALSE),
(20240116, '2024-01-16', 'Tuesday', 16, 1, 'January', 'Q1', 2024, FALSE),

-- February 2024 (14 days to make 30 total)
(20240201, '2024-02-01', 'Thursday', 1, 2, 'February', 'Q1', 2024, FALSE),
(20240202, '2024-02-02', 'Friday', 2, 2, 'February', 'Q1', 2024, FALSE),
(20240203, '2024-02-03', 'Saturday', 3, 2, 'February', 'Q1', 2024, TRUE),
(20240204, '2024-02-04', 'Sunday', 4, 2, 'February', 'Q1', 2024, TRUE),
(20240205, '2024-02-05', 'Monday', 5, 2, 'February', 'Q1', 2024, FALSE),
(20240206, '2024-02-06', 'Tuesday', 6, 2, 'February', 'Q1', 2024, FALSE),
(20240207, '2024-02-07', 'Wednesday', 7, 2, 'February', 'Q1', 2024, FALSE),
(20240208, '2024-02-08', 'Thursday', 8, 2, 'February', 'Q1', 2024, FALSE),
(20240209, '2024-02-09', 'Friday', 9, 2, 'February', 'Q1', 2024, FALSE),
(20240210, '2024-02-10', 'Saturday', 10, 2, 'February', 'Q1', 2024, TRUE),
(20240211, '2024-02-11', 'Sunday', 11, 2, 'February', 'Q1', 2024, TRUE),
(20240212, '2024-02-12', 'Monday', 12, 2, 'February', 'Q1', 2024, FALSE),
(20240213, '2024-02-13', 'Tuesday', 13, 2, 'February', 'Q1', 2024, FALSE),
(20240214, '2024-02-14', 'Wednesday', 14, 2, 'February', 'Q1', 2024, FALSE);

-- ============================================
-- 2. DIM_PRODUCT: 15 products across 3 categories
-- ============================================
INSERT INTO dim_product (product_id, product_name, category, subcategory, unit_price) VALUES
-- Electronics (6 products)
('P001', 'Samsung Galaxy S21 Ultra', 'Electronics', 'Smartphones', 79999.00),
('P002', 'Apple MacBook Pro 14"', 'Electronics', 'Laptops', 189999.00),
('P003', 'Sony WH-1000XM5 Headphones', 'Electronics', 'Audio', 29990.00),
('P004', 'Dell 27" 4K Monitor', 'Electronics', 'Monitors', 32999.00),
('P005', 'OnePlus Nord CE 3', 'Electronics', 'Smartphones', 26999.00),
('P006', 'Samsung 55" QLED TV', 'Electronics', 'Televisions', 64999.00),

-- Fashion (6 products)
('P007', 'Levi''s 511 Slim Jeans', 'Fashion', 'Clothing', 3499.00),
('P008', 'Nike Air Max 270', 'Fashion', 'Footwear', 12995.00),
('P009', 'Adidas Originals T-Shirt', 'Fashion', 'Clothing', 1499.00),
('P010', 'Puma RS-X Sneakers', 'Fashion', 'Footwear', 8999.00),
('P011', 'H&M Formal Shirt', 'Fashion', 'Clothing', 1999.00),
('P012', 'Reebok Trackpants', 'Fashion', 'Clothing', 2299.00),

-- Groceries (3 products)
('P013', 'Organic Almonds 500g', 'Groceries', 'Dry Fruits', 899.00),
('P014', 'Basmati Rice 5kg', 'Groceries', 'Grains', 650.00),
('P015', 'iPhone 13 Pro', 'Electronics', 'Smartphones', 99999.00);  -- Extra electronics

-- ============================================
-- 3. DIM_CUSTOMER: 12 customers across 4 cities
-- ============================================
INSERT INTO dim_customer (customer_id, customer_name, city, state, customer_segment) VALUES
-- Bangalore (3 customers)
('C001', 'Rahul Sharma', 'Bangalore', 'Karnataka', 'Premium'),
('C006', 'Anjali Mehta', 'Bangalore', 'Karnataka', 'Premium'),
('C008', 'Pooja Iyer', 'Bangalore', 'Karnataka', 'Regular'),

-- Mumbai (3 customers)
('C002', 'Priya Patel', 'Mumbai', 'Maharashtra', 'Premium'),
('C007', 'Ravi Verma', 'Mumbai', 'Maharashtra', 'Regular'),
('C012', 'Lakshmi Krishnan', 'Mumbai', 'Maharashtra', 'New'),

-- Delhi (3 customers)
('C003', 'Amit Kumar', 'Delhi', 'Delhi', 'Premium'),
('C010', 'Deepa Gupta', 'Delhi', 'Delhi', 'Premium'),
('C011', 'Arjun Rao', 'Delhi', 'Delhi', 'Regular'),

-- Chennai (3 customers)
('C005', 'Vikram Singh', 'Chennai', 'Tamil Nadu', 'Regular'),
('C009', 'Karthik Nair', 'Chennai', 'Tamil Nadu', 'New'),
('C004', 'Sneha Reddy', 'Chennai', 'Tamil Nadu', 'Premium');

-- ============================================
-- 4. FACT_SALES: 40 sales transactions
-- ============================================
INSERT INTO fact_sales (date_key, product_key, customer_key, quantity_sold, unit_price, discount_amount, total_amount) VALUES
-- January Weekday Sales (20 transactions)
(20240102, 1, 1, 1, 79999.00, 0, 79999.00),
(20240102, 3, 2, 2, 29990.00, 1000.00, 58980.00),
(20240103, 7, 3, 1, 3499.00, 0, 3499.00),
(20240103, 8, 4, 1, 12995.00, 500.00, 12495.00),
(20240104, 2, 5, 1, 189999.00, 5000.00, 184999.00),
(20240104, 5, 6, 1, 26999.00, 0, 26999.00),
(20240105, 9, 7, 3, 1499.00, 0, 4497.00),
(20240105, 4, 8, 1, 32999.00, 0, 32999.00),
(20240108, 6, 9, 1, 64999.00, 2000.00, 62999.00),
(20240108, 10, 10, 2, 8999.00, 0, 17998.00),
(20240109, 11, 11, 1, 1999.00, 0, 1999.00),
(20240109, 12, 12, 1, 2299.00, 0, 2299.00),
(20240110, 13, 1, 5, 899.00, 100.00, 4395.00),
(20240110, 14, 2, 2, 650.00, 0, 1300.00),
(20240111, 15, 3, 1, 99999.00, 3000.00, 96999.00),
(20240111, 1, 4, 1, 79999.00, 0, 79999.00),
(20240112, 3, 5, 1, 29990.00, 0, 29990.00),
(20240112, 7, 6, 2, 3499.00, 0, 6998.00),
(20240115, 8, 7, 1, 12995.00, 0, 12995.00),
(20240115, 2, 8, 1, 189999.00, 10000.00, 179999.00),

-- January Weekend Sales (5 transactions - higher quantities)
(20240106, 5, 9, 2, 26999.00, 500.00, 53498.00),
(20240106, 9, 10, 5, 1499.00, 0, 7495.00),
(20240107, 4, 11, 1, 32999.00, 1000.00, 31999.00),
(20240113, 6, 12, 1, 64999.00, 0, 64999.00),
(20240113, 10, 1, 3, 8999.00, 500.00, 26497.00),

-- February Weekday Sales (10 transactions)
(20240201, 11, 2, 3, 1999.00, 0, 5997.00),
(20240201, 12, 3, 1, 2299.00, 0, 2299.00),
(20240202, 13, 4, 10, 899.00, 500.00, 8490.00),
(20240202, 14, 5, 3, 650.00, 0, 1950.00),
(20240205, 15, 6, 1, 99999.00, 5000.00, 94999.00),
(20240205, 1, 7, 1, 79999.00, 0, 79999.00),
(20240206, 3, 8, 2, 29990.00, 1000.00, 58980.00),
(20240206, 7, 9, 1, 3499.00, 0, 3499.00),
(20240207, 8, 10, 1, 12995.00, 0, 12995.00),
(20240207, 2, 11, 1, 189999.00, 8000.00, 181999.00),

-- February Weekend Sales (5 transactions)
(20240203, 5, 12, 1, 26999.00, 0, 26999.00),
(20240203, 9, 1, 2, 1499.00, 0, 2998.00),
(20240210, 4, 2, 1, 32999.00, 0, 32999.00),
(20240210, 6, 3, 1, 64999.00, 2000.00, 62999.00),
(20240211, 10, 4, 2, 8999.00, 0, 17998.00);


SELECT 'DATA WAREHOUSE LOADING COMPLETE' as status;

SELECT 'dim_date' as table_name, COUNT(*) as record_count FROM dim_date
UNION ALL
SELECT 'dim_product', COUNT(*) FROM dim_product
UNION ALL
SELECT 'dim_customer', COUNT(*) FROM dim_customer
UNION ALL
SELECT 'fact_sales', COUNT(*) FROM fact_sales;

SELECT 'All data loaded successfully!' as completion_status;