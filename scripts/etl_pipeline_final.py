# etl_final.py
# ETL Pipeline for loading data into EXISTING MySQL tables
import pandas as pd
import numpy as np
import re
from datetime import datetime
import mysql.connector
from mysql.connector import Error
import os
import sys

print("="*70)
print("FLEXIMART ETL PIPELINE - LOAD DATA TO EXISTING TABLES")
print("="*70)

# ============================================
# CONFIGURATION - UPDATE THESE!
# ============================================
DB_CONFIG = {
    'host': 'localhost',
    'database': 'fleximart',  # Must match your database name
    'user': 'root',           # Your MySQL username
    'password': 'smruti@01',           # Your MySQL password
    'port': 3306
}

# ============================================
# PATH HELPER FUNCTIONS
# ============================================
def get_project_root():
    """Get project root path"""
    current_dir = os.path.dirname(os.path.abspath(__file__))
    return os.path.dirname(current_dir)  # Go up one level

def get_data_path(filename):
    """Get full path to data file"""
    return os.path.join(get_project_root(), 'data', filename)

def get_output_path(filename):
    """Get full path to output file"""
    output_dir = os.path.join(get_project_root(), 'output')
    os.makedirs(output_dir, exist_ok=True)
    return os.path.join(output_dir, filename)

# ============================================
# DATABASE FUNCTIONS
# ============================================
def test_connection():
    """Test database connection"""
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        cursor.execute("SELECT DATABASE()")
        db_name = cursor.fetchone()[0]
        print(f"✓ Connected to database: {db_name}")
        
        # Check tables
        cursor.execute("SHOW TABLES")
        tables = [table[0] for table in cursor.fetchall()]
        print(f"✓ Found {len(tables)} tables: {', '.join(tables)}")
        
        cursor.close()
        conn.close()
        return True
        
    except Error as e:
        print(f"✗ Connection error: {e}")
        return False

# ============================================
# EXTRACT FUNCTIONS
# ============================================
def extract_data():
    """Read all CSV files"""
    print("\n" + "="*70)
    print("STEP 1: EXTRACT - READING CSV FILES")
    print("="*70)
    
    data_summary = {}
    
    try:
        # Read customers
        customers_path = get_data_path('customer_raw.csv')
        print(f"Reading customers from: {customers_path}")
        customers = pd.read_csv(customers_path)
        data_summary['customers'] = len(customers)
        print(f"  ✓ {len(customers)} records")
        
        # Read products
        products_path = get_data_path('products_raw.csv')
        print(f"Reading products from: {products_path}")
        products = pd.read_csv(products_path)
        data_summary['products'] = len(products)
        print(f"  ✓ {len(products)} records")
        
        # Read sales
        sales_path = get_data_path('sales_raw.csv')
        print(f"Reading sales from: {sales_path}")
        sales = pd.read_csv(sales_path)
        data_summary['sales'] = len(sales)
        print(f"  ✓ {len(sales)} records")
        
        print(f"\n✓ EXTRACTION COMPLETE: Total {sum(data_summary.values())} records")
        return customers, products, sales, data_summary
        
    except Exception as e:
        print(f"✗ Extraction failed: {e}")
        return None, None, None, {}

# ============================================
# TRANSFORM FUNCTIONS
# ============================================
def clean_customers(df):
    """Clean customers data"""
    print("\n" + "-"*70)
    print("CLEANING CUSTOMERS DATA")
    print("-"*70)
    
    original = len(df)
    df_clean = df.copy()
    
    # 1. Remove duplicates
    df_clean = df_clean.drop_duplicates(subset=['customer_id'])
    dupes_removed = original - len(df_clean)
    
    # 2. Clean text
    for col in ['first_name', 'last_name', 'email', 'city']:
        df_clean[col] = df_clean[col].astype(str).str.strip()
    
    # 3. Handle missing emails
    missing_emails = df_clean['email'].isna().sum()
    df_clean['email'] = df_clean['email'].fillna('no_email@placeholder.com')
    
    # 4. Standardize phone
    def format_phone(phone):
        if pd.isna(phone):
            return None
        digits = re.sub(r'\D', '', str(phone))
        if len(digits) == 10:
            return f"+91-{digits}"
        elif len(digits) == 11 and digits.startswith('0'):
            return f"+91-{digits[1:]}"
        return str(phone)
    
    df_clean['phone'] = df_clean['phone'].apply(format_phone)
    
    # 5. Capitalize city
    df_clean['city'] = df_clean['city'].str.title()
    
    # 6. Standardize date
    def fix_date(date_str):
        if pd.isna(date_str):
            return '1900-01-01'
        date_str = str(date_str)
        formats = ['%Y-%m-%d', '%d/%m/%Y', '%m-%d-%Y', '%d-%m-%Y']
        for fmt in formats:
            try:
                return datetime.strptime(date_str, fmt).strftime('%Y-%m-%d')
            except:
                continue
        return '1900-01-01'
    
    df_clean['registration_date'] = df_clean['registration_date'].apply(fix_date)
    
    # Summary
    print(f"Original records: {original}")
    print(f"Duplicates removed: {dupes_removed}")
    print(f"Missing emails filled: {missing_emails}")
    print(f"Cleaned records: {len(df_clean)}")
    
    return df_clean

def clean_products(df):
    """Clean products data"""
    print("\n" + "-"*70)
    print("CLEANING PRODUCTS DATA")
    print("-"*70)
    
    original = len(df)
    df_clean = df.copy()
    
    # 1. Remove duplicates
    df_clean = df_clean.drop_duplicates()
    dupes_removed = original - len(df_clean)
    
    # 2. Clean text
    df_clean['product_name'] = df_clean['product_name'].astype(str).str.strip()
    
    # 3. Standardize category
    def fix_category(cat):
        cat = str(cat).strip().lower()
        if 'electron' in cat:
            return 'Electronics'
        elif 'fashion' in cat:
            return 'Fashion'
        elif 'grocer' in cat:
            return 'Groceries'
        return cat.title()
    
    df_clean['category'] = df_clean['category'].apply(fix_category)
    
    # 4. Handle missing prices
    df_clean['price'] = pd.to_numeric(df_clean['price'], errors='coerce')
    missing_prices = df_clean['price'].isna().sum()
    
    # Fill with category average
    cat_avg = df_clean.groupby('category')['price'].transform('mean')
    df_clean['price'] = df_clean['price'].fillna(cat_avg)
    df_clean['price'] = df_clean['price'].fillna(0)
    
    # 5. Handle missing stock
    df_clean['stock_quantity'] = pd.to_numeric(df_clean['stock_quantity'], errors='coerce')
    missing_stock = df_clean['stock_quantity'].isna().sum()
    df_clean['stock_quantity'] = df_clean['stock_quantity'].fillna(0).astype(int)
    
    # Summary
    print(f"Original records: {original}")
    print(f"Duplicates removed: {dupes_removed}")
    print(f"Missing prices filled: {missing_prices}")
    print(f"Missing stock filled: {missing_stock}")
    print(f"Cleaned records: {len(df_clean)}")
    
    return df_clean

# ============================================
# LOAD FUNCTIONS
# ============================================
def load_customers(df):
    """Load customers to database"""
    print("\n" + "-"*70)
    print("LOADING CUSTOMERS TO DATABASE")
    print("-"*70)
    
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        
        loaded = 0
        errors = 0
        
        for _, row in df.iterrows():
            try:
                sql = """
                INSERT INTO customers (first_name, last_name, email, phone, city, registration_date)
                VALUES (%s, %s, %s, %s, %s, %s)
                """
                values = (
                    row['first_name'], row['last_name'], row['email'],
                    row['phone'], row['city'], row['registration_date']
                )
                cursor.execute(sql, values)
                loaded += 1
            except Error as e:
                if "Duplicate entry" not in str(e):
                    print(f"  Error: {e}")
                errors += 1
        
        conn.commit()
        cursor.close()
        conn.close()
        
        print(f"Records attempted: {len(df)}")
        print(f"Successfully loaded: {loaded}")
        print(f"Errors/skipped: {errors}")
        
        return loaded
        
    except Error as e:
        print(f"✗ Database error: {e}")
        return 0

def load_products(df):
    """Load products to database"""
    print("\n" + "-"*70)
    print("LOADING PRODUCTS TO DATABASE")
    print("-"*70)
    
    try:
        conn = mysql.connector.connect(**DB_CONFIG)
        cursor = conn.cursor()
        
        loaded = 0
        errors = 0
        
        for _, row in df.iterrows():
            try:
                sql = """
                INSERT INTO products (product_name, category, price, stock_quantity)
                VALUES (%s, %s, %s, %s)
                """
                values = (
                    row['product_name'], row['category'],
                    float(row['price']), int(row['stock_quantity'])
                )
                cursor.execute(sql, values)
                loaded += 1
            except Error as e:
                print(f"  Error: {e}")
                errors += 1
        
        conn.commit()
        cursor.close()
        conn.close()
        
        print(f"Records attempted: {len(df)}")
        print(f"Successfully loaded: {loaded}")
        print(f"Errors: {errors}")
        
        return loaded
        
    except Error as e:
        print(f"✗ Database error: {e}")
        return 0

# ============================================
# REPORT GENERATION
# ============================================
def generate_report(customers_original, customers_clean, customers_loaded,
                    products_original, products_clean, products_loaded):
    """Generate data quality report"""
    print("\n" + "="*70)
    print("GENERATING DATA QUALITY REPORT")
    print("="*70)
    
    report = f"""DATA QUALITY REPORT
{'='*80}

1. EXECUTIVE SUMMARY
{'-'*80}
ETL Pipeline executed on: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}
Total files processed: 2 (customers, products)
Total raw records: {len(customers_original) + len(products_original)}
Total cleaned records: {len(customers_clean) + len(products_clean)}
Total loaded to database: {customers_loaded + products_loaded}

2. CUSTOMERS DATA PROCESSING
{'-'*80}
File: customers_raw.csv
Records processed: {len(customers_original)}
Duplicate records removed: {len(customers_original) - len(customers_clean)}
Missing values handled (emails): {customers_original['email'].isna().sum()}
Records loaded successfully: {customers_loaded}
Success rate: {(customers_loaded/len(customers_clean))*100:.1f}%

Transformations applied:
• Duplicate customer records removed
• Missing email addresses replaced with placeholder
• Phone numbers standardized to +91-XXXXXXXXXX format
• City names capitalized
• Date formats standardized to YYYY-MM-DD

3. PRODUCTS DATA PROCESSING
{'-'*80}
File: products_raw.csv
Records processed: {len(products_original)}
Duplicate records removed: {len(products_original) - len(products_clean)}
Missing values handled (prices): {products_original['price'].isna().sum()}
Missing values handled (stock): {products_original['stock_quantity'].isna().sum()}
Records loaded successfully: {products_loaded}
Success rate: {(products_loaded/len(products_clean))*100:.1f}%

Transformations applied:
• Duplicate product records removed
• Category names standardized (Electronics, Fashion, Groceries)
• Missing prices filled with category averages
• Missing stock quantities set to 0

4. SALES DATA (NOT LOADED - FOR REFERENCE)
{'-'*80}
File: sales_raw.csv
Note: Sales data requires conversion to orders/order_items schema
      This will be handled in subsequent processing

5. DATA QUALITY METRICS
{'-'*80}
Overall data quality score: {((len(customers_clean)+len(products_clean))/(len(customers_original)+len(products_original))*100):.1f}%
Total duplicates removed: {(len(customers_original)-len(customers_clean))+(len(products_original)-len(products_clean))}
Total missing values handled: {
    customers_original['email'].isna().sum() + 
    products_original['price'].isna().sum() + 
    products_original['stock_quantity'].isna().sum()
}

6. DATABASE LOAD STATISTICS
{'-'*80}
Database: fleximart
Tables populated: customers, products
Total inserts: {customers_loaded + products_loaded}
Execution status: COMPLETED

{'='*80}
END OF REPORT
{'='*80}
"""
    
    # Save report
    report_path = get_output_path('data_quality_report.txt')
    with open(report_path, 'w', encoding='utf-8') as f:
        f.write(report)
    
    print(report)
    print(f"\n✓ Report saved to: {report_path}")
    
    return report_path

# ============================================
# MAIN FUNCTION
# ============================================
def main():
    """Main ETL function"""
    
    # Step 0: Get password
    if not DB_CONFIG['password']:
        password = input("\nEnter MySQL password (press Enter if no password): ").strip()
        DB_CONFIG['password'] = password
    
    # Test connection
    if not test_connection():
        print("Cannot proceed without database connection.")
        return
    
    # Step 1: Extract
    customers_raw, products_raw, sales_raw, summary = extract_data()
    if customers_raw is None:
        return
    
    # Step 2: Transform
    customers_clean = clean_customers(customers_raw)
    products_clean = clean_products(products_raw)
    
    # Save cleaned data
    customers_clean.to_csv(get_output_path('customers_clean.csv'), index=False)
    products_clean.to_csv(get_output_path('products_clean.csv'), index=False)
    print("\n✓ Cleaned data saved to output folder")
    
    # Step 3: Load
    customers_loaded = load_customers(customers_clean)
    products_loaded = load_products(products_clean)
    
    # Step 4: Generate report
    report_path = generate_report(
        customers_raw, customers_clean, customers_loaded,
        products_raw, products_clean, products_loaded
    )
    
    # Final summary
    print("\n" + "="*70)
    print("ETL PIPELINE COMPLETED!")
    print("="*70)
    print("\nDELIVERABLES GENERATED:")
    print(f"1. data_quality_report.txt - {report_path}")
    print(f"2. customers_clean.csv - {get_output_path('customers_clean.csv')}")
    print(f"3. products_clean.csv - {get_output_path('products_clean.csv')}")
    print(f"4. Data loaded into MySQL tables: {customers_loaded} customers, {products_loaded} products")
    
    print("\nNEXT STEPS:")
    print("1. Verify data in MySQL Workbench:")
    print("   SELECT COUNT(*) FROM customers;")
    print("   SELECT COUNT(*) FROM products;")
    print("2. Create schema_documentation.md")
    print("3. Create business_queries.sql")

if __name__ == "__main__":
    main()