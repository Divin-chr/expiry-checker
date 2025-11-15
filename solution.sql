SET SERVEROUTPUT ON;
-- Super Simple Product Expiration Tracker with Discount System - Middle School Level

-- DEMO: Collections, Records, and GOTO with Dynamic Pricing

DECLARE
    -- Step 1: Define a RECORD (like a template for product info)
    TYPE product_record IS RECORD (
        name         VARCHAR2(100),
        days_left    NUMBER,
        original_price NUMBER,
        discount_percent NUMBER,
        sale_price   NUMBER
    );

    -- Step 2: Define COLLECTIONS (like lists/arrays)
    -- Collection 1: List of product records with pricing
    TYPE products_list IS TABLE OF product_record;
    v_products products_list;

    -- Variables
    v_i NUMBER;
    v_found BOOLEAN := FALSE;

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== DEMO: Collections, Records, GOTO + Dynamic Discount System ===');
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Discount Rule: 2% off for every day less to 14-day mark');
    DBMS_OUTPUT.PUT_LINE('Example: 5 days left = (14-5) × 2% = 18% discount');
    DBMS_OUTPUT.PUT_LINE('');

    -- Get product data with discount calculation
    DBMS_OUTPUT.PUT_LINE('Step 1: Loading products and calculating discounts...');
    SELECT product_record(
        product_name,
        TRUNC(expiry_date) - TRUNC(SYSDATE),
        price,
        CASE
            WHEN TRUNC(expiry_date) - TRUNC(SYSDATE) <= 0 THEN 100
            WHEN TRUNC(expiry_date) - TRUNC(SYSDATE) > 14 THEN 0
            ELSE (14 - (TRUNC(expiry_date) - TRUNC(SYSDATE))) * 2
        END,
        ROUND(price * (1 - CASE
            WHEN TRUNC(expiry_date) - TRUNC(SYSDATE) <= 0 THEN 1
            WHEN TRUNC(expiry_date) - TRUNC(SYSDATE) > 14 THEN 0
            ELSE (14 - (TRUNC(expiry_date) - TRUNC(SYSDATE))) * 2 / 100
        END), 2)
    )
    BULK COLLECT INTO v_products
    FROM products
    ORDER BY product_id;
    
    DBMS_OUTPUT.PUT_LINE('Loaded ' || v_products.COUNT || ' products');
    DBMS_OUTPUT.PUT_LINE('');

    -- Show each product with pricing
    DBMS_OUTPUT.PUT_LINE('Step 2: Show each product with discount pricing:');
    DBMS_OUTPUT.PUT_LINE(LPAD('-', 90, '-'));
    FOR i IN 1 .. v_products.COUNT LOOP
        IF v_products(i).days_left <= 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                RPAD(v_products(i).name, 20) || ' | Days: ' || LPAD('EXPIRED', 8) || 
                ' | Price: $' || TO_CHAR(v_products(i).original_price, '9.99') || ' → NO SALE'
            );
        ELSIF v_products(i).discount_percent = 0 THEN
            DBMS_OUTPUT.PUT_LINE(
                RPAD(v_products(i).name, 20) || ' | Days: ' || LPAD(v_products(i).days_left, 8) || 
                ' | Price: $' || TO_CHAR(v_products(i).original_price, '9.99') || ' (Regular Price)'
            );
        ELSE
            DBMS_OUTPUT.PUT_LINE(
                RPAD(v_products(i).name, 20) || ' | Days: ' || LPAD(v_products(i).days_left, 8) || 
                ' | Discount: ' || LPAD(ROUND(v_products(i).discount_percent, 1), 5) || '% | ' ||
                'Was: $' || TO_CHAR(v_products(i).original_price, '9.99') || ' → NOW: $' || TO_CHAR(v_products(i).sale_price, '9.99')
            );
        END IF;
    END LOOP;
    DBMS_OUTPUT.PUT_LINE(LPAD('-', 90, '-'));
    DBMS_OUTPUT.PUT_LINE('');

    -- Use GOTO to find expired product
    DBMS_OUTPUT.PUT_LINE('Step 3: Find the first EXPIRED product using GOTO:');
    
    <<search_loop>>
    FOR i IN 1 .. v_products.COUNT LOOP
        IF v_products(i).days_left <= 0 THEN
            DBMS_OUTPUT.PUT_LINE('  --> FOUND EXPIRED! ' || v_products(i).name);
            v_found := TRUE;
            GOTO jump_here;  -- JUMP OUT OF LOOP!
        END IF;
    END LOOP;

    <<jump_here>>
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Step 4: Revenue Strategy');
    DBMS_OUTPUT.PUT_LINE('Instead of throwing away expired products:');
    DBMS_OUTPUT.PUT_LINE('  - Sell expiring items at discount (recover 30-70% value)');
    DBMS_OUTPUT.PUT_LINE('  - Donate truly expired items (tax deduction)');
    DBMS_OUTPUT.PUT_LINE('  - Result: Less waste + More profit');
    DBMS_OUTPUT.PUT_LINE('');

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

PROMPT Demo complete!
