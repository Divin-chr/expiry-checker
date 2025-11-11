SET SERVEROUTPUT ON;
-- Super Simple Product Expiration Tracker - Middle School Level

-- DEMO: Collections, Records, and GOTO
DECLARE
    -- Step 1: Define a RECORD (like a template for product info)
    TYPE product_record IS RECORD (
        name  VARCHAR2(100),
        days_left  NUMBER
    );

    -- Step 2: Define COLLECTIONS (like lists/arrays)
    -- Collection 1: List of product names
    TYPE names_list IS TABLE OF VARCHAR2(100) INDEX BY PLS_INTEGER;
    v_names names_list;

    -- Collection 2: List of product records
    TYPE products_list IS TABLE OF product_record;
    v_products products_list;

    -- Variables
    v_i NUMBER;
    v_found BOOLEAN := FALSE;

BEGIN
    DBMS_OUTPUT.PUT_LINE('=== DEMO: Collections, Records, GOTO ===');
    DBMS_OUTPUT.PUT_LINE('');

    -- Get product data from database
    DBMS_OUTPUT.PUT_LINE('Step 1: Loading products from database into a collection...');
    SELECT product_record(product_name, TRUNC(expiry_date) - TRUNC(SYSDATE))
    BULK COLLECT INTO v_products
    FROM products
    ORDER BY product_id;
    
    DBMS_OUTPUT.PUT_LINE('Loaded ' || v_products.COUNT || ' products');
    DBMS_OUTPUT.PUT_LINE('');

    -- Show each product
    DBMS_OUTPUT.PUT_LINE('Step 2: Show each product from the collection:');
    FOR i IN 1 .. v_products.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE(
            '  Product: ' || v_products(i).name || 
            ' | Days left: ' || v_products(i).days_left
        );
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('');

    -- Fill the names collection
    DBMS_OUTPUT.PUT_LINE('Step 3: Copy product names to another collection:');
    FOR i IN 1 .. v_products.COUNT LOOP
        v_names(i) := v_products(i).name;
        DBMS_OUTPUT.PUT_LINE('  Added: ' || v_names(i));
    END LOOP;
    DBMS_OUTPUT.PUT_LINE('');

    -- Use GOTO to find expired product
    DBMS_OUTPUT.PUT_LINE('Step 4: Find the first EXPIRED product using GOTO:');
    
    <<search_loop>>
    FOR i IN 1 .. v_products.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE('  Checking: ' || v_products(i).name);
        
        IF v_products(i).days_left <= 0 THEN
            DBMS_OUTPUT.PUT_LINE('    --> FOUND EXPIRED! ' || v_products(i).name);
            v_found := TRUE;
            GOTO jump_here;  -- JUMP OUT OF LOOP!
        END IF;
    END LOOP;

    <<jump_here>>
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Done! Expired product found: ' || 
        CASE WHEN v_found THEN 'YES' ELSE 'NO' END);
    DBMS_OUTPUT.PUT_LINE('');

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

PROMPT Demo complete!
