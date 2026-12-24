# ANALYST_WH was created by hand (Block 5b) and imported into Terraform (Day 5).
import {
  to = snowflake_warehouse.analyst_wh
  id = "ANALYST_WH"
}

resource "snowflake_warehouse" "analyst_wh" {
  name                      = "ANALYST_WH"
  warehouse_type            = "STANDARD"
  warehouse_size            = "XSMALL"
  auto_suspend              = 60
  enable_query_acceleration = false
}