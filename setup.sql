SET SERVEROUTPUT ON;
-- Simplified schema setup: 2 tables only

-- Cleanup existing objects
BEGIN
   FOR r IN (SELECT table_name FROM user_tables WHERE table_name IN (
       'PRODUCTS',
       'EXPIRY_ALERTS'
   )) LOOP
      EXECUTE IMMEDIATE 'DROP TABLE ' || r.table_name || ' CASCADE CONSTRAINTS';
   END LOOP;
END;
/


-- Products table with expiry date and discount calculation
CREATE TABLE products (
    product_id    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_name  VARCHAR2(100) NOT NULL,
    category      VARCHAR2(50),
    expiry_date   DATE NOT NULL,
    quantity      NUMBER(10,2) DEFAULT 1,
    price         NUMBER(10,2),
    discounted_price NUMBER(10,2),
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Expiry alerts table
CREATE TABLE expiry_alerts (
    alert_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id    NUMBER NOT NULL,
    alert_type    VARCHAR2(20),  -- WARNING, URGENT, EXPIRED
    days_remaining NUMBER,
    alert_date    DATE DEFAULT SYSDATE,
    acknowledged  CHAR(1) DEFAULT 'N',
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_alert_product FOREIGN KEY (product_id) 
        REFERENCES products(product_id)
);

-- Insert sample products
INSERT INTO products (product_name, category, expiry_date, quantity, price) VALUES
('Milk', 'Dairy', TRUNC(SYSDATE) + 5, 2, 3.99);

INSERT INTO products (product_name, category, expiry_date, quantity, price) VALUES
('Bread', 'Bakery', TRUNC(SYSDATE) + 2, 5, 2.50);

INSERT INTO products (product_name, category, expiry_date, quantity, price) VALUES
('Yogurt', 'Dairy', TRUNC(SYSDATE) + 10, 3, 2.99);

INSERT INTO products (product_name, category, expiry_date, quantity, price) VALUES
('Cheese', 'Dairy', TRUNC(SYSDATE) - 2, 1, 5.99);

INSERT INTO products (product_name, category, expiry_date, quantity, price) VALUES
('Apple Juice', 'Beverages', TRUNC(SYSDATE) + 25, 4, 1.99);

COMMIT;

PROMPT Setup complete - 2 tables created and sample data loaded.

