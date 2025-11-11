# Simple Product Expiration Tracker with PL/SQL Collections, Records, and GOTO

A minimal Oracle SQL system to track product expiration dates while demonstrating PL/SQL Collections, Records, and GOTO statements.

## What You'll Learn

### 1. PL/SQL RECORDS
A RECORD is a data structure with multiple fields (like a row). The demo creates:
```sql
TYPE product_record IS RECORD (
    product_id    NUMBER,
    product_name  VARCHAR2(100),
    category      VARCHAR2(50),
    expiry_date   DATE,
    days_left     NUMBER
);
```

### 2. PL/SQL COLLECTIONS

**Collection Type 1: Associative Array (INDEX BY)**
- Key-value pairs indexed by numbers
- Sparse array (can skip index numbers)
- Used to store product names

```sql
TYPE product_names_array IS TABLE OF VARCHAR2(100) INDEX BY PLS_INTEGER;
v_names product_names_array;
```

**Collection Type 2: Nested Table (TABLE OF)**
- Dense array of records
- Automatically indexed from 1 onwards
- Used to store multiple product records

```sql
TYPE product_table IS TABLE OF product_record;
v_products product_table;  -- Collection of records
```

**BULK COLLECT**: Fetch multiple rows into a collection in one statement
```sql
SELECT product_record(...) BULK COLLECT INTO v_products FROM products;
```

### 3. GOTO Statement

GOTO is used to jump from one point to another (generally discouraged but useful for breaking out of nested loops):

```sql
<<check_products_loop>>
FOR i IN 1 .. v_products.COUNT LOOP
    FOR j IN 1 .. LENGTH(v_products(i).product_name) LOOP
        IF v_products(i).days_left <= 0 THEN
            GOTO exit_search;  -- Jump out of both loops
        END IF;
    END LOOP;
END LOOP;

<<exit_search>>
-- This label is where GOTO jumps to
NULL;
```

## Tables (2 only)

### products
- product_id, product_name, category, expiry_date, quantity, price

### expiry_alerts  
- alert_id, product_id, alert_type (WARNING/URGENT/EXPIRED), days_remaining, acknowledged

## Quick Start

Run all at once:
```sql
@run_all.sql
```

Or step-by-step:
```sql
@setup.sql      -- Creates tables and sample data
@solution.sql   -- Creates PL/SQL package with demo procedures
@tests.sql      -- Runs tests and Collections/Records/GOTO demo
```

## Procedure to See the Demo

```sql
SET SERVEROUTPUT ON;
EXEC expiry_tracker.demo_collections_records_goto;
```

This will output:
- STEP 1: Fetches all products into a collection of records
- STEP 2: Iterates through the records
- STEP 3: Populates an associative array with product names
- STEP 4: Uses GOTO to jump out of nested loops
- STEP 5: Shows summary using collection data

## Example Output

```
========== DEMO: Collections, Records, GOTO ==========

STEP 1: Fetching products into collection of records...
Loaded 5 products into collection

STEP 2: Iterating through product RECORDS:
Record [1]: Milk | Dairy | Days left: 5
Record [2]: Bread | Bakery | Days left: 2
...

STEP 3: Populating associative array with product names:
  [1] = Milk
  [2] = Bread
...

STEP 4: Using GOTO to find first expired product:
FOUND! Expired product: Cheese
(Jumped out using GOTO statement)

Search completed. Iterations performed: 25
Expired product found: YES

STEP 5: Summary of all products from collection:
Product [1]: Milk (Days left: 5)
Product [2]: Bread (Days left: 2)
...
```

## Key Concepts Demonstrated

| Concept | Example | Purpose |
|---------|---------|---------|
| **RECORD** | `product_record IS RECORD (...)` | Group related fields together |
| **ASSOCIATIVE ARRAY** | `TABLE OF VARCHAR2(100) INDEX BY PLS_INTEGER` | Key-value storage |
| **NESTED TABLE** | `TABLE OF product_record` | Ordered collection of records |
| **BULK COLLECT** | `SELECT ... BULK COLLECT INTO v_products` | Fetch multiple rows efficiently |
| **GOTO** | `GOTO label_name` | Jump to a label (escape nested loops) |

## Sample Products
- Milk: expires in 5 days → WARNING
- Bread: expires in 2 days → URGENT
- Yogurt: expires in 10 days → no alert
- Cheese: already expired (−2 days) → EXPIRED
- Apple Juice: expires in 25 days → no alert