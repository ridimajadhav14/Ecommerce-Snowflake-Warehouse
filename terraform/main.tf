# ---------- Compute -------------------------------------------------
resource "snowflake_warehouse" "wh" {
  name                      = "${var.env}_WH"
  warehouse_type            = "STANDARD"
  warehouse_size            = "XSMALL"
  auto_suspend              = 60
  initially_suspended       = true
  enable_query_acceleration = false
  comment                   = "Managed by Terraform"
}

# ---------- Database + schemas (the layers) -------------------------
resource "snowflake_database" "olist" {
  name    = "OLIST_${var.env}"
  comment = "Managed by Terraform"
}

resource "snowflake_schema" "raw" {
  database = snowflake_database.olist.name
  name     = "RAW"
}

resource "snowflake_schema" "staging" {
  database = snowflake_database.olist.name
  name     = "STAGING"
}

resource "snowflake_schema" "marts" {
  database = snowflake_database.olist.name
  name     = "MARTS"
}