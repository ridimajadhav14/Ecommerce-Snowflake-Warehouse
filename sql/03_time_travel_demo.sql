-- =====================================================================
-- 03_time_travel_demo.sql
-- Time Travel demo on ORDERS_DEMO (a clone), so real data is untouched.
-- Run in one Snowsight worksheet (the session variable must survive).
-- =====================================================================

USE ROLE SYSADMIN;
USE WAREHOUSE OLIST_WH;
USE SCHEMA OLIST.RAW;

-- ---------- 1. The mistake: UPDATE without WHERE ---------------------
SELECT COUNT_IF(ORDER_STATUS = 'delivered') AS delivered_before FROM ORDERS_DEMO;
UPDATE ORDERS_DEMO SET ORDER_STATUS = 'canceled';
SET bad_query_id = LAST_QUERY_ID();

-- ---------- 2. Look at the past --------------------------------------
SELECT COUNT_IF(ORDER_STATUS = 'delivered') AS delivered_before_mistake
FROM ORDERS_DEMO BEFORE(STATEMENT => $bad_query_id);
-- Other options: AT(OFFSET => -300)  or  AT(TIMESTAMP => '...'::timestamp_ltz)

-- ---------- 3. Undo: clone from the past + swap ----------------------
CREATE OR REPLACE TABLE ORDERS_DEMO_RESTORED
  CLONE ORDERS_DEMO BEFORE(STATEMENT => $bad_query_id);
ALTER TABLE ORDERS_DEMO SWAP WITH ORDERS_DEMO_RESTORED;
DROP TABLE ORDERS_DEMO_RESTORED;

-- ---------- 4. Drop and undrop ---------------------------------------
DROP TABLE ORDERS_DEMO;
SHOW TABLES HISTORY LIKE 'ORDERS_DEMO';
UNDROP TABLE ORDERS_DEMO;

-- ---------- 5. Retention ---------------------------------------------
-- Default retention is 1 day (Enterprise allows up to 90; more = more storage cost).
-- ALTER TABLE ORDERS_DEMO SET DATA_RETENTION_TIME_IN_DAYS = 7;
-- After retention ends, data moves to Fail-safe (7 days, recoverable only by Snowflake support).