-- Run complete demo of Product Expiration Tracking System
SET SERVEROUTPUT ON SIZE 1000000;
SET LINESIZE 120;
SET PAGESIZE 50;

PROMPT Installing Product Expiration Tracking System...
PROMPT ============================================

PROMPT Step 1: Creating schema objects and sample data...
@setup.sql

PROMPT Step 2: Installing PL/SQL package and scheduler job...
@solution.sql

PROMPT Step 3: Running test suite...
@tests.sql

PROMPT Installation and testing complete.