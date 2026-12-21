-- =====================================================================
-- 04_analyst_role.sql
-- Read-only ANALYST role: can read the star schema (DEV_MARTS) only.
-- =====================================================================
USE ROLE ACCOUNTADMIN;   -- in a real company: SECURITYADMIN manages roles/grants

CREATE WAREHOUSE IF NOT EXISTS ANALYST_WH
  WAREHOUSE_TYPE = 'STANDARD'
  WAREHOUSE_SIZE = 'XSMALL'
  AUTO_SUSPEND = 60
  AUTO_RESUME = TRUE
  INITIALLY_SUSPENDED = TRUE;

CREATE ROLE IF NOT EXISTS ANALYST;

GRANT USAGE  ON WAREHOUSE ANALYST_WH            TO ROLE ANALYST;
GRANT USAGE  ON DATABASE  OLIST                 TO ROLE ANALYST;
GRANT USAGE  ON SCHEMA    OLIST.DEV_MARTS       TO ROLE ANALYST;
GRANT SELECT ON ALL TABLES    IN SCHEMA OLIST.DEV_MARTS TO ROLE ANALYST;
GRANT SELECT ON FUTURE TABLES IN SCHEMA OLIST.DEV_MARTS TO ROLE ANALYST;  -- dbt recreates tables

GRANT ROLE ANALYST TO ROLE SYSADMIN;             -- keep it in the role hierarchy

-- Give it to yourself for testing
SET me = CURRENT_USER();
GRANT ROLE ANALYST TO USER IDENTIFIER($me);

-- Test it in isolation (secondary roles would otherwise add your other roles' privileges)
-- USE ROLE ANALYST; USE SECONDARY ROLES NONE; USE WAREHOUSE ANALYST_WH;
-- SELECT COUNT(*) FROM OLIST.DEV_MARTS.FACT_ORDER_ITEMS;  -- works
-- SELECT COUNT(*) FROM OLIST.RAW.ORDERS;                  -- blocked
-- USE SECONDARY ROLES ALL; USE ROLE SYSADMIN;