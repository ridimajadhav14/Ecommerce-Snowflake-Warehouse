# E-commerce Data Warehouse on Snowflake

## Business problem
An online marketplace needs trustworthy reporting on sales, payments, delivery
performance and customer reviews — with correct history when customers move,
sellers relocate or products are recategorized.

## Data
Olist Brazilian e-commerce dataset (~100k orders, 2016–2018), from Kaggle.

## Design (star schema)
- Dimensions: dim_customer, dim_seller, dim_product, dim_date (SCD Type 2 on customer, seller, product)
- Facts: fact_order_items, fact_payments, fact_reviews, fact_order_fulfillment

## Tech
Snowflake · dbt · Terraform · Fivetran · Apache Iceberg · Python · pytest · GitHub Actions

## How to run
_Coming soon_

## Key findings
_Coming soon_