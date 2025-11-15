-- Run complete demo of Product Expiration Tracking System
SET SERVEROUTPUT ON SIZE 1000000;
SET LINESIZE 120;
SET PAGESIZE 50;

PROMPT ========================================
PROMPT PRODUCT EXPIRATION TRACKER SYSTEM
PROMPT With 2% Daily Discount Calculator
PROMPT ========================================
PROMPT

PROMPT Step 1: Setting up database schema...
@setup.sql

PROMPT
PROMPT Step 2: Running Collections/Records/GOTO demo...
@solution.sql

PROMPT
PROMPT Step 3: Calculating and applying discounts...
@discount_calculator.sql

PROMPT
PROMPT ========================================
PROMPT SYSTEM COMPLETE
PROMPT ========================================
