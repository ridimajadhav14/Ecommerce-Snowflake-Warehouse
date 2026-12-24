-- Iceberg demo (practice only): same data, open table format
-- Runs in Snowsight as SYSADMIN. Uses Snowflake storage, so no AWS setup is needed.

USE ROLE SYSADMIN;
USE WAREHOUSE OLIST_WH;

CREATE SCHEMA IF NOT EXISTS OLIST.ICEBERG_DEMO
  COMMENT = 'Practice only: Iceberg demo';

-- 1) Create an Iceberg copy of fact_order_items.
-- Lesson: Iceberg supports microsecond timestamps only, so TIMESTAMP_NTZ(9)
-- fails. Cast to TIMESTAMP_NTZ(6). Olist times are whole seconds, so nothing is lost.
CREATE ICEBERG TABLE OLIST.ICEBERG_DEMO.FACT_ORDER_ITEMS_ICEBERG
  CATALOG = 'SNOWFLAKE'
  EXTERNAL_VOLUME = 'SNOWFLAKE_MANAGED'
AS
SELECT
  * EXCLUDE (purchased_at),
  purchased_at::TIMESTAMP_NTZ(6) AS purchased_at
FROM OLIST.DEV_MARTS.FACT_ORDER_ITEMS;

-- Same data as the normal table: 112,650 rows, R$15,843,553.24
SELECT COUNT(*) AS row_count, ROUND(SUM(item_total), 2) AS revenue
FROM OLIST.ICEBERG_DEMO.FACT_ORDER_ITEMS_ICEBERG;

-- 2) Compare with the normal table: is_iceberg = Y vs N; Iceberg ~6.4 MB vs ~12.0 MB
SHOW TABLES LIKE 'FACT_ORDER_ITEMS%' IN DATABASE OLIST;

-- 3) Look inside: path to the current metadata file (version 00001)
SELECT SYSTEM$GET_ICEBERG_TABLE_INFORMATION('OLIST.ICEBERG_DEMO.FACT_ORDER_ITEMS_ICEBERG');

-- 4) A change writes a new metadata version (00002). Deleted 542 canceled items.
DELETE FROM OLIST.ICEBERG_DEMO.FACT_ORDER_ITEMS_ICEBERG
WHERE order_status = 'canceled';

SELECT SYSTEM$GET_ICEBERG_TABLE_INFORMATION('OLIST.ICEBERG_DEMO.FACT_ORDER_ITEMS_ICEBERG');

-- 5) Time Travel reads the older snapshot: 112,108 now vs 112,650 before the delete
SELECT COUNT(*) AS row_count FROM OLIST.ICEBERG_DEMO.FACT_ORDER_ITEMS_ICEBERG;

SELECT COUNT(*) AS row_count_before_delete
FROM OLIST.ICEBERG_DEMO.FACT_ORDER_ITEMS_ICEBERG AT(OFFSET => -60*5);

-- 6) Clean up (practice only)
-- DROP SCHEMA OLIST.ICEBERG_DEMO;