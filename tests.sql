SET SERVEROUTPUT ON SIZE 100000;

-- Simple tests for Product Expiration Tracking System
DECLARE
    v_count NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('========== Tests Start ==========');
    
    -- Test 1: Verify setup data
    SELECT COUNT(*) INTO v_count FROM products;
    DBMS_OUTPUT.PUT_LINE('Test 1 - Products loaded: ' || v_count || ' (Expected: 5)');
    
    -- Test 2: Check for expiring products
    SELECT COUNT(*) INTO v_count FROM products 
    WHERE TRUNC(expiry_date) - TRUNC(SYSDATE) <= 7;
    DBMS_OUTPUT.PUT_LINE('Test 2 - Products expiring in 7 days: ' || v_count);
    
    -- Test 3: Run the expiry check procedure
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Running expiry check procedure...');
    expiry_tracker.check_expiring_products;
    
    -- Test 4: Check if alerts were created
    SELECT COUNT(*) INTO v_count FROM expiry_alerts;
    DBMS_OUTPUT.PUT_LINE('Test 4 - Alerts created: ' || v_count);
    
    -- Test 5: Display expiring products
    DBMS_OUTPUT.PUT_LINE('');
    expiry_tracker.show_expiring_products(7);
    
    -- Test 6: Display alerts
    DBMS_OUTPUT.PUT_LINE('');
    expiry_tracker.show_alerts;
    
    -- Test 7: RUN DEMO - Collections, Records, and GOTO
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Test 7 - Running Collections, Records, and GOTO demo:');
    expiry_tracker.demo_collections_records_goto;
    
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('========== Tests Complete ==========');
    
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
        RAISE;
END;
/