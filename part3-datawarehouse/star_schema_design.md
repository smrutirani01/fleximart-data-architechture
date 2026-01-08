# Star Schema Design for FlexiMart Data Warehouse

## Section 1: Schema Overview

### FACT TABLE: fact_sales
**Grain:** One row per product per order line item
**Business Process:** Sales transactions
**Measures (Numeric Facts):**
- quantity_sold: Number of units sold (INT)
- unit_price: Price per unit at time of sale (DECIMAL(10,2))
- discount_amount: Discount applied to the line item (DECIMAL(10,2))
- total_amount: Final amount (quantity × unit_price - discount) (DECIMAL(10,2))

**Foreign Keys:**
- date_key → dim_date.date_key
- product_key → dim_product.product_key
- customer_key → dim_customer.customer_key

### DIMENSION TABLE: dim_date
**Purpose:** Date dimension for time-based analysis
**Type:** Conformed dimension (shared across facts)
**Attributes:**
- date_key (PK): Surrogate key, integer format YYYYMMDD (e.g., 20240115)
- full_date: Actual date (DATE)
- day_of_week: Monday, Tuesday, etc. (VARCHAR(10))
- day_of_month: 1-31 (INT)
- month: 1-12 (INT)
- month_name: January, February, etc. (VARCHAR(10))
- quarter: Q1, Q2, Q3, Q4 (VARCHAR(2))
- year: 2023, 2024, etc. (INT)
- is_weekend: Boolean (TRUE for Saturday/Sunday)

### DIMENSION TABLE: dim_product
**Purpose:** Product dimension for product-based analysis
**Attributes:**
- product_key (PK): Surrogate key, auto-increment
- product_id: Natural key from source system (VARCHAR(20))
- product_name: Name of product (VARCHAR(100))
- category: Product category (VARCHAR(50))
- subcategory: Product subcategory (VARCHAR(50))
- unit_price: Current unit price (DECIMAL(10,2))

### DIMENSION TABLE: dim_customer
**Purpose:** Customer dimension for customer analysis
**Attributes:**
- customer_key (PK): Surrogate key, auto-increment
- customer_id: Natural key from source system (VARCHAR(20))
- customer_name: Concatenated first and last name (VARCHAR(100))
- city: Customer city (VARCHAR(50))
- state: Customer state (VARCHAR(50))
- customer_segment: Assigned customer segment (VARCHAR(20))

## Section 2: Design Decisions (150 words)

The granularity was chosen at the transaction line-item level to enable detailed analysis while maintaining manageable table sizes. This grain supports drill-down to individual products within orders, essential for inventory and product performance analysis. Surrogate keys were selected over natural keys for several reasons: they provide consistent integer identifiers for faster joins, decouple the data warehouse from source system changes, and enable handling of slowly changing dimensions through type 2 tracking.

This star schema design optimally supports business intelligence requirements. The denormalized dimension tables enable fast query performance by minimizing joins. The date dimension facilitates time intelligence functions like year-over-year comparisons and moving averages. Product and customer dimensions support segmentation and categorization analysis. Fact table measures are additive across all dimensions, enabling roll-up aggregations at any hierarchy level while maintaining the ability to drill down to transactional detail when needed.

## Section 3: Sample Data Flow

**Source Transaction:**
Order #101, Customer "Rahul Sharma" (customer_id: C001), Product "Samsung Galaxy S21" (product_id: P001), Quantity: 1, Unit Price: ₹45,999, Date: 2024-01-15

**Transformed to Data Warehouse:**

**fact_sales:**
{
    date_key: 20240115,
    product_key: 5,
    customer_key: 12,
    quantity_sold: 1,
    unit_price: 45999.00,
    discount_amount: 0.00,
    total_amount: 45999.00
}

**dim_date:**
{
    date_key: 20240115,
    full_date: '2024-01-15',
    day_of_week: 'Monday',
    day_of_month: 15,
    month: 1,
    month_name: 'January',
    quarter: 'Q1',
    year: 2024,
    is_weekend: false
}

**dim_product:**
{
    product_key: 5,
    product_id: 'P001',
    product_name: 'Samsung Galaxy S21',
    category: 'Electronics',
    subcategory: 'Smartphones',
    unit_price: 45999.00
}

**dim_customer:**
{
    customer_key: 12,
    customer_id: 'C001',
    customer_name: 'Rahul Sharma',
    city: 'Bangalore',
    state: 'Karnataka',
    customer_segment: 'Premium'
}

This transformation demonstrates how operational data is structured for analytical processing, enabling efficient queries across time, product, and customer dimensions.
