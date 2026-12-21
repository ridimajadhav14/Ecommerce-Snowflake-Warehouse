-- =====================================================================
-- 02_streams_tasks_demo.sql
-- Demo of incremental loading with a Stream, MERGE and a Task.
-- Runs on a CLONE of ORDERS, so the real dbt project is untouched.
-- =====================================================================

USE ROLE SYSADMIN;
USE WAREHOUSE OLIST_WH;
USE SCHEMA OLIST.RAW;

-- ---------- 1. Demo tables + stream ---------------------------------
CREATE OR REPLACE TABLE ORDERS_DEMO CLONE ORDERS;          -- zero-copy clone
CREATE OR REPLACE TABLE ORDERS_LANDING LIKE ORDERS;        -- empty "inbox"
CREATE OR REPLACE STREAM ORDERS_LANDING_STREAM ON TABLE ORDERS_LANDING;


-- ---------- 2. New data arrives in the inbox ------------------------
INSERT INTO ORDERS_LANDING
    (ORDER_ID, CUSTOMER_ID, ORDER_STATUS, ORDER_PURCHASE_TIMESTAMP)
VALUES
    ('TESTORDER0001', '9ef432eb6251297304e76186b10a928d', 'processing', '2018-09-01 10:00:00'),
    ('e481f51cbdc54678b7cc49136f2d6af7', '9ef432eb6251297304e76186b10a928d', 'canceled', '2017-10-02 10:56:33');

SELECT ORDER_ID, ORDER_STATUS, METADATA$ACTION, METADATA$ISUPDATE
FROM ORDERS_LANDING_STREAM;


-- ---------- 3. MERGE: apply the stream's changes to ORDERS_DEMO -----
MERGE INTO ORDERS_DEMO AS t
USING (
    SELECT * FROM ORDERS_LANDING_STREAM
    WHERE METADATA$ACTION = 'INSERT'
) AS s
ON t.ORDER_ID = s.ORDER_ID
WHEN MATCHED THEN UPDATE SET
    t.ORDER_STATUS = s.ORDER_STATUS
WHEN NOT MATCHED THEN INSERT
    (ORDER_ID, CUSTOMER_ID, ORDER_STATUS, ORDER_PURCHASE_TIMESTAMP)
    VALUES (s.ORDER_ID, s.CUSTOMER_ID, s.ORDER_STATUS, s.ORDER_PURCHASE_TIMESTAMP);


-- Check the result
SELECT
    (SELECT ORDER_STATUS FROM ORDERS_DEMO WHERE ORDER_ID = 'e481f51cbdc54678b7cc49136f2d6af7') AS demo_status,
    (SELECT ORDER_STATUS FROM ORDERS      WHERE ORDER_ID = 'e481f51cbdc54678b7cc49136f2d6af7') AS real_status,
    (SELECT COUNT(*) FROM ORDERS_DEMO)            AS demo_rows,
    (SELECT COUNT(*) FROM ORDERS_LANDING_STREAM)  AS rows_left_in_stream;


-- ---------- 4. Task: run the MERGE automatically every minute -------
USE ROLE ACCOUNTADMIN;
GRANT EXECUTE TASK ON ACCOUNT TO ROLE SYSADMIN;   -- one-time permission
USE ROLE SYSADMIN;

CREATE OR REPLACE TASK MERGE_ORDERS_TASK
  WAREHOUSE = OLIST_WH
  SCHEDULE  = '1 MINUTE'
  WHEN SYSTEM$STREAM_HAS_DATA('ORDERS_LANDING_STREAM')
AS
  MERGE INTO ORDERS_DEMO AS t
  USING (
      SELECT * FROM ORDERS_LANDING_STREAM
      WHERE METADATA$ACTION = 'INSERT'
  ) AS s
  ON t.ORDER_ID = s.ORDER_ID
  WHEN MATCHED THEN UPDATE SET
      t.ORDER_STATUS = s.ORDER_STATUS
  WHEN NOT MATCHED THEN INSERT
      (ORDER_ID, CUSTOMER_ID, ORDER_STATUS, ORDER_PURCHASE_TIMESTAMP)
      VALUES (s.ORDER_ID, s.CUSTOMER_ID, s.ORDER_STATUS, s.ORDER_PURCHASE_TIMESTAMP);

ALTER TASK MERGE_ORDERS_TASK RESUME;              -- switch it ON

SHOW TASKS LIKE 'MERGE_ORDERS_TASK';


-- ---------- 5. Switch off after the demo ----------------------------
-- Monitor runs in Snowsight: Database Explorer -> OLIST -> RAW -> Tasks
-- -> MERGE_ORDERS_TASK -> Run History (only real runs are shown).
ALTER TASK MERGE_ORDERS_TASK SUSPEND;