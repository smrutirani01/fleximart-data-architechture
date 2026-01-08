## 1. Database Overview
- **Database Name**: fleximart
- **Purpose**: E-commerce transactional database for FlexiMart
- **Engine**: MySQL
- **Normalization**: 3rd Normal Form (3NF)

## 2. Entity Relationship Diagram
CUSTOMERS(1) ----< ORDERS(M)
||
||
PRODUCTS(1) ----< ORDER_ITEMS(M)

## 3. Table Details

### Table: customers
**Purpose**: Stores customer personal and contact information

| Column | Data Type | Constraints | Description |
|--------|-----------|-------------|-------------|
| customer_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique customer identifier |
| first_name | VARCHAR(50) | NOT NULL | Customer's first name |
| last_name | VARCHAR(50) | NOT NULL | Customer's last name |
| email | VARCHAR(100) | UNIQUE, NOT NULL | Customer's email address |
| phone | VARCHAR(20) | NULL | Contact phone number |
| city | VARCHAR(50) | NULL | Customer's city |
| registration_date | DATE | NULL | Date of registration |

**Relationships**:
- One-to-Many with `orders` table (one customer can have many orders)

### Table: products
**Purpose**: Stores product catalog information

| Column | Data Type | Constraints | Description |
|--------|-----------|-------------|-------------|
| product_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique product identifier |
| product_name | VARCHAR(100) | NOT NULL | Name of the product |
| category | VARCHAR(50) | NOT NULL | Product category |
| price | DECIMAL(10,2) | NOT NULL | Product price |
| stock_quantity | INT | DEFAULT 0 | Available stock quantity |

**Relationships**:
- One-to-Many with `order_items` table (one product can be in many order items)

### Table: orders
**Purpose**: Stores order header information

| Column | Data Type | Constraints | Description |
|--------|-----------|-------------|-------------|
| order_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique order identifier |
| customer_id | INT | FOREIGN KEY, NOT NULL | Reference to customer |
| order_date | DATE | NOT NULL | Date of order placement |
| total_amount | DECIMAL(10,2) | NOT NULL | Total order amount |
| status | VARCHAR(20) | DEFAULT 'Pending' | Order status |

**Relationships**:
- Many-to-One with `customers` table (many orders belong to one customer)
- One-to-Many with `order_items` table (one order contains many items)

### Table: order_items
**Purpose**: Stores individual line items within orders

| Column | Data Type | Constraints | Description |
|--------|-----------|-------------|-------------|
| order_item_id | INT | PRIMARY KEY, AUTO_INCREMENT | Unique item identifier |
| order_id | INT | FOREIGN KEY, NOT NULL | Reference to order |
| product_id | INT | FOREIGN KEY, NOT NULL | Reference to product |
| quantity | INT | NOT NULL | Quantity purchased |
| unit_price | DECIMAL(10,2) | NOT NULL | Price per unit at time of purchase |
| subtotal | DECIMAL(10,2) | NOT NULL | Line total (quantity × unit_price) |

**Relationships**:
- Many-to-One with `orders` table (many items belong to one order)
- Many-to-One with `products` table (many items reference one product)

## 4. Sample Data

### customers (Sample Records)
| customer_id | first_name | last_name | email | phone | city | registration_date |
|-------------|------------|-----------|-------|-------|------|-------------------|
| 1 | Rahul | Sharma | rahul.sharma@gmail.com | +91-9876543210 | Bangalore | 2023-01-15 |
| 2 | Priya | Patel | priya.patel@yahoo.com | +91-9988776655 | Mumbai | 2023-02-20 |
| 3 | Amit | Kumar | no_email@placeholder.com | +91-9765432109 | Delhi | 2023-03-10 |

### products (Sample Records)
| product_id | product_name | category | price | stock_quantity |
|------------|--------------|----------|-------|----------------|
| 1 | Samsung Galaxy S21 | Electronics | 45999.00 | 150 |
| 2 | Nike Running Shoes | Fashion | 3499.00 | 80 |
| 3 | Organic Almonds | Groceries | 899.00 | 200 |

## 5. Normalization Analysis

### First Normal Form (1NF)
- All tables have primary keys
- All columns contain atomic values
- No repeating groups or arrays

### Second Normal Form (2NF)
- All tables are in 1NF
- All non-key attributes are fully functionally dependent on the primary key
- No partial dependencies exist

### Third Normal Form (3NF)
- All tables are in 2NF
- No transitive dependencies exist
- Example: Customer city is only in `customers` table, not duplicated in `orders`

### Benefits of 3NF Design:
1. **Minimized Data Redundancy**: Each fact stored only once
2. **Data Integrity**: Foreign key constraints maintain referential integrity
3. **Update Efficiency**: Single point updates for customer/product information
4. **Storage Optimization**: Reduced storage requirements
5. **Query Performance**: Proper indexing possible on primary and foreign keys

### Functional Dependencies:
- `customers`: customer_id → {first_name, last_name, email, phone, city, registration_date}
- `products`: product_id → {product_name, category, price, stock_quantity}
- `orders`: order_id → {customer_id, order_date, total_amount, status}
- `order_items`: order_item_id → {order_id, product_id, quantity, unit_price, subtotal}

## 6. Indexes and Constraints
- Primary Keys: customer_id, product_id, order_id, order_item_id
- Foreign Keys: orders.customer_id, order_items.order_id, order_items.product_id
- Unique Constraint: customers.email
- Default Values: orders.status = 'Pending', products.stock_quantity = 0

## 7. Data Types Justification
- DECIMAL(10,2): For currency values (10 digits total, 2 decimal places)
- VARCHAR: Variable length strings for names and descriptions
- DATE: For date-only values without time
- INT: For counts and identifiers