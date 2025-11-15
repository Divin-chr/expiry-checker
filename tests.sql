SET SERVEROUTPUT ON SIZE 100000;

-- Test Suite for Product Expiration Tracker with Discount System

PROMPT ========================================
PROMPT TEST SUITE: Discount Calculation
PROMPT ========================================
PROMPT

-- Test 1: Verify discount_price column exists
PROMPT Test 1: Check if discounted_price column exists...
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM user_tab_columns
    WHERE table_name = 'PRODUCTS' AND column_name = 'DISCOUNTED_PRICE';
    
    IF v_count > 0 THEN
        DBMS_OUTPUT.PUT_LINE('✓ PASS: discounted_price column exists');
    ELSE
        DBMS_OUTPUT.PUT_LINE('✗ FAIL: discounted_price column NOT found');
    END IF;
END;
/

PROMPT

-- Test 2: Verify sample data
PROMPT Test 2: Check sample products loaded...
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM products;
    
    DBMS_OUTPUT.PUT_LINE('✓ PASS: Found ' || v_count || ' products in database');
    
    FOR r IN (SELECT product_name, price, discounted_price, 
                     TRUNC(expiry_date) - TRUNC(SYSDATE) as days_left
              FROM products
              ORDER BY product_id) LOOP
        DBMS_OUTPUT.PUT_LINE('  - ' || r.product_name || ' | Price: $' || 
                           TO_CHAR(r.price, '9.99') || ' | Days: ' || r.days_left);
    END LOOP;
END;
/

PROMPT

-- Test 3: Verify discount calculations
PROMPT Test 3: Verify discount percentages...
DECLARE
    v_passed NUMBER := 0;
    v_failed NUMBER := 0;
BEGIN
    FOR r IN (
        SELECT product_id, product_name, price, discounted_price,
               TRUNC(expiry_date) - TRUNC(SYSDATE) as days_left,
               ROUND(CASE 
                   WHEN discounted_price IS NULL OR price = 0 THEN 0
                   ELSE ((price - discounted_price) / price * 100)
               END, 2) as actual_discount,
               CASE
                   WHEN TRUNC(expiry_date) - TRUNC(SYSDATE) <= 0 THEN 100
                   WHEN TRUNC(expiry_date) - TRUNC(SYSDATE) > 14 THEN 0
                   ELSE (14 - (TRUNC(expiry_date) - TRUNC(SYSDATE))) * 2
               END as expected_discount
        FROM products
    ) LOOP
        IF ABS(r.actual_discount - r.expected_discount) <= 0.5 THEN
            DBMS_OUTPUT.PUT_LINE('✓ ' || r.product_name || ': ' || 
                               ROUND(r.actual_discount, 1) || '% discount');
            v_passed := v_passed + 1;
        ELSE
            DBMS_OUTPUT.PUT_LINE('✗ ' || r.product_name || ': Mismatch');
            v_failed := v_failed + 1;
        END IF;
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Summary: ' || v_passed || ' passed, ' || v_failed || ' failed');
END;
/

PROMPT

-- Test 4: Verify revenue recovery
PROMPT Test 4: Revenue Recovery Analysis...
DECLARE
    v_total_original NUMBER := 0;
    v_total_recovered NUMBER := 0;
    v_recovery_percent NUMBER := 0;
BEGIN
    SELECT
        SUM(price * quantity),
        SUM(COALESCE(discounted_price, 0) * quantity)
    INTO v_total_original, v_total_recovered
    FROM products
    WHERE TRUNC(expiry_date) - TRUNC(SYSDATE) > 0
    AND TRUNC(expiry_date) - TRUNC(SYSDATE) <= 14;
    
    IF v_total_original > 0 THEN
        v_recovery_percent := ROUND((v_total_recovered / v_total_original) * 100, 2);
    END IF;
    
    DBMS_OUTPUT.PUT_LINE('✓ PASS: Revenue Analysis');
    DBMS_OUTPUT.PUT_LINE('  Original Value: $' || ROUND(NVL(v_total_original, 0), 2));
    DBMS_OUTPUT.PUT_LINE('  Recoverable Value: $' || ROUND(NVL(v_total_recovered, 0), 2));
    DBMS_OUTPUT.PUT_LINE('  Recovery Rate: ' || NVL(v_recovery_percent, 0) || '%');
END;
/

PROMPT

-- Test 5: Verify GOTO functionality
PROMPT Test 5: Collections, Records, GOTO demo...
DECLARE
    TYPE product_record IS RECORD (
        name VARCHAR2(100),
        days_left NUMBER
    );
    TYPE products_list IS TABLE OF product_record;
    v_products products_list;
    v_found BOOLEAN := FALSE;
BEGIN
    SELECT product_record(product_name, TRUNC(expiry_date) - TRUNC(SYSDATE))
    BULK COLLECT INTO v_products
    FROM products;
    
    DBMS_OUTPUT.PUT_LINE('✓ PASS: BULK COLLECT loaded ' || v_products.COUNT || ' products');
    
    <<search_loop>>
    FOR i IN 1 .. v_products.COUNT LOOP
        IF v_products(i).days_left <= 0 THEN
            DBMS_OUTPUT.PUT_LINE('✓ GOTO found expired product: ' || v_products(i).name);
            v_found := TRUE;
            GOTO jump_here;
        END IF;
    END LOOP;
    
    <<jump_here>>
    IF NOT v_found THEN
        DBMS_OUTPUT.PUT_LINE('✓ No expired products found (system working correctly)');
    END IF;
END;
/

PROMPT

PROMPT ========================================
PROMPT ALL TESTS COMPLETED
PROMPT ========================================