# Bring the hand-made ANALYST_WH (Block 5b) under Terraform
import {
  to = snowflake_warehouse.analyst_wh
  id = "ANALYST_WH"
}

resource "snowflake_warehouse" "analyst_wh" {
  name           = "ANALYST_WH"
  warehouse_type = "STANDARD"
  warehouse_size = "XSMALL"
  auto_suspend   = 60
}