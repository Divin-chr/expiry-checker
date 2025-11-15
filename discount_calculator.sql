SET SERVEROUTPUT ON;
-- Discount Calculator: Apply 2% discount for every day less to expiry date

CREATE OR REPLACE PROCEDURE calculate_discount IS
    TYPE product_record IS RECORD (
        product_id       products.product_id%TYPE,
        product_name     products.product_name%TYPE,
        original_price   products.price%TYPE,
        days_to_expiry   NUMBER,
        discount_percent NUMBER,
        discounted_price NUMBER
    );

    TYPE product_table IS TABLE OF product_record;
    v_products product_table;
    v_i NUMBER;

BEGIN
    DBMS_OUTPUT.PUT_LINE('========== Discount Calculation System ==========');
    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('Rule: 2% discount for every day less to expiry');
    DBMS_OUTPUT.PUT_LINE('Example: 5 days left = 10% discount (5 days × 2%)');
    DBMS_OUTPUT.PUT_LINE(LPAD('-', 100, '-'));
    DBMS_OUTPUT.PUT_LINE('');

    -- Step 1: Fetch all products
    DBMS_OUTPUT.PUT_LINE('Step 1: Fetching all products...');
    SELECT 
        product_record(
            p.product_id,
            p.product_name,
            p.price,
            TRUNC(p.expiry_date) - TRUNC(SYSDATE),
            CASE
                WHEN TRUNC(p.expiry_date) - TRUNC(SYSDATE) <= 0 THEN 100  -- Expired: 100% off (no sale)
                WHEN TRUNC(p.expiry_date) - TRUNC(SYSDATE) > 14 THEN 0    -- Fresh: no discount
                ELSE (14 - (TRUNC(p.expiry_date) - TRUNC(SYSDATE))) * 2   -- 2% per day less than 14 days
            END,
            ROUND(p.price * (1 - CASE
                WHEN TRUNC(p.expiry_date) - TRUNC(SYSDATE) <= 0 THEN 1    -- Expired: no price
                WHEN TRUNC(p.expiry_date) - TRUNC(SYSDATE) > 14 THEN 0    -- Fresh: full price
                ELSE (14 - (TRUNC(p.expiry_date) - TRUNC(SYSDATE))) * 2 / 100
            END), 2)
        )
    BULK COLLECT INTO v_products
    FROM products p
    ORDER BY p.expiry_date;

    DBMS_OUTPUT.PUT_LINE('Loaded ' || v_products.COUNT || ' products');
    DBMS_OUTPUT.PUT_LINE('');

    -- Step 2: Display discount calculations
    DBMS_OUTPUT.PUT_LINE('Step 2: Calculating discounts for each product:');
    DBMS_OUTPUT.PUT_LINE(LPAD('-', 100, '-'));

    FOR i IN 1 .. v_products.COUNT LOOP
        v_products(i).discount_percent := CASE
            WHEN v_products(i).days_to_expiry <= 0 THEN 100
            WHEN v_products(i).days_to_expiry > 14 THEN 0
            ELSE (14 - v_products(i).days_to_expiry) * 2
        END;

        v_products(i).discounted_price := ROUND(v_products(i).original_price * (1 - v_products(i).discount_percent / 100), 2);

        DBMS_OUTPUT.PUT_LINE(
            RPAD(v_products(i).product_name, 20) || ' | ' ||
            'Days left: ' || LPAD(CASE WHEN v_products(i).days_to_expiry < 0 THEN 0 ELSE v_products(i).days_to_expiry END, 3) || ' | ' ||
            'Discount: ' || LPAD(ROUND(v_products(i).discount_percent, 2), 6) || '% | ' ||
            'Original: $' || LPAD(TO_CHAR(v_products(i).original_price, '9.99'), 7) || ' | ' ||
            'New Price: $' || LPAD(TO_CHAR(v_products(i).discounted_price, '9.99'), 7)
        );
    END LOOP;

    DBMS_OUTPUT.PUT_LINE(LPAD('-', 100, '-'));
    DBMS_OUTPUT.PUT_LINE('');

    -- Step 3: Update database with calculated discounts
    DBMS_OUTPUT.PUT_LINE('Step 3: Updating database with calculated discounts...');

    FOR i IN 1 .. v_products.COUNT LOOP
        UPDATE products
        SET discounted_price = v_products(i).discounted_price,
            updated_at = CURRENT_TIMESTAMP
        WHERE product_id = v_products(i).product_id;
    END LOOP;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Updated ' || v_products.COUNT || ' products in database');
    DBMS_OUTPUT.PUT_LINE('');

    -- Step 4: Show savings summary
    DBMS_OUTPUT.PUT_LINE('Step 4: Revenue Impact Summary:');
    DBMS_OUTPUT.PUT_LINE(LPAD('-', 100, '-'));

    DECLARE
        v_total_original NUMBER := 0;
        v_total_discounted NUMBER := 0;
        v_total_savings NUMBER := 0;
    BEGIN
        SELECT
            SUM(p.price * p.quantity),
            SUM(COALESCE(p.discounted_price, p.price) * p.quantity),
            SUM((p.price - COALESCE(p.discounted_price, p.price)) * p.quantity)
        INTO v_total_original, v_total_discounted, v_total_savings
        FROM products p
        WHERE TRUNC(p.expiry_date) - TRUNC(SYSDATE) <= 14
        AND TRUNC(p.expiry_date) - TRUNC(SYSDATE) > 0;

        DBMS_OUTPUT.PUT_LINE('Products expiring in 1-14 days:');
        DBMS_OUTPUT.PUT_LINE('  Total Original Value: $' || ROUND(v_total_original, 2));
        DBMS_OUTPUT.PUT_LINE('  Total Discounted Value: $' || ROUND(v_total_discounted, 2));
        DBMS_OUTPUT.PUT_LINE('  Revenue Lost (but prevents waste): $' || ROUND(v_total_savings, 2));
        DBMS_OUTPUT.PUT_LINE('');
        DBMS_OUTPUT.PUT_LINE(' Strategy: Sell at discount to recover most value instead of throwing away 100%');
    END;

    DBMS_OUTPUT.PUT_LINE('');
    DBMS_OUTPUT.PUT_LINE('========== Discount Calculation Complete ==========');

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ERROR: ' || SQLERRM);
        RAISE;
END calculate_discount;
/

-- Run the discount calculation
EXEC calculate_discount;
