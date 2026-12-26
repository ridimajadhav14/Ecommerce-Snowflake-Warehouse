# E-commerce Data Warehouse on Snowflake

![CI](https://github.com/ridimajadhav14/Ecommerce-Snowflake-Warehouse/actions/workflows/ci.yml/badge.svg)

**Stack:** Snowflake · dbt · Terraform · GitHub Actions · Fivetran · Apache Iceberg · DuckDB · Python

An end-to-end data warehouse for a Brazilian e-commerce marketplace (Olist): raw CSVs loaded into Snowflake, modeled into a tested star schema with full customer, seller and product history using dbt, provisioned with Terraform, checked automatically on every pull request, and turned into business insights on delivery, reviews and sales.

**Business problem:** trustworthy reporting on sales, delivery performance and customer experience, with history that stays correct when customers move, sellers relocate or products are recategorized.

---

## Key findings

| Finding | Number |
|---|---|
| Late deliveries are a small share of orders but drive most of the worst reviews | **~7%** of delivered orders, but **~37%** of 1-star reviews |
| Review score falls with every extra day of delay | **4.29** stars on time → **1.70** stars when 8+ days late |
| Black Friday 2017 demand spike | **1,166** orders on Nov 24, about **5.7×** a normal day; the following week stayed about **1.8×** higher |
| Delivery time depends heavily on the customer's state | **8.7** days in São Paulo vs **29.3** days in Roraima (3× slower) |
| Freight is a much bigger share of the price in remote states | **13.8%** of item price in São Paulo vs **28.5%** in Roraima |
| Delivery estimates are very cautious | Orders arrived **11.9 days earlier** than the estimated date on average |
| Payments without products | **R$162,591.95** was paid on **775** orders that have no items (mostly unavailable or canceled) |

![Dashboard](docs/images/dashboard.png)

### Recommendations

- **Fix delivery speed in the North and Northeast first:** late orders drive most 1-star reviews, and these states wait up to 3× longer than São Paulo
- **Tighten delivery estimates:** orders arrive ~12 days early on average, so shorter, still-safe estimates could improve conversion without hurting reviews
- **Audit payments on orders without items:** R$162,591.95 was collected on 775 orders with no products, which needs a refund or data check

---

## How it works

```mermaid
flowchart LR
    A["Olist CSVs<br/>9 files, 1.55M rows"] -->|COPY INTO| B[("Snowflake<br/>RAW")]
    S["Google Sheet<br/>delivery targets"] -->|Fivetran| B
    B --> C["dbt staging"]
    C --> D["dbt intermediate"]
    D --> E["dbt snapshots<br/>SCD Type 2"]
    E --> F["dbt marts<br/>star schema"]
    F --> G["Snowsight<br/>dashboard"]
    F -->|Parquet export| H[("DuckDB<br/>local copy")]
    T["Terraform"] -.->|warehouses, roles, grants| B
    CI["GitHub Actions"] -.->|dbt build + tests on every PR| F
```

![dbt lineage](docs/images/lineage.png)

### Star schema

| Table | Grain | Rows |
|---|---|---|
| `fact_order_items` | one row per item sold | 112,650 |
| `fact_payments` | one row per payment | 103,886 |
| `fact_reviews` | one row per review per order | 99,224 |
| `fact_order_fulfillment` | one row per order, with every delivery milestone | 99,441 |
| `dim_customer` | one row per customer version (SCD2) | 96,098 |
| `dim_product` | one row per product version (SCD2) | 32,953 |
| `dim_seller` | one row per seller version (SCD2) | 3,096 |
| `dim_date` | one row per day, 2016–2018 | 1,096 |

Each fact row links to the dimension version that was true **at the time of the order**:

![SCD2 history](docs/images/scd2_history.png)

---

## What I worked on

**Snowflake:** virtual warehouses, stages, `COPY INTO` (load and unload), file formats, resource monitors, RBAC and least-privilege roles, key-pair authentication, service users, Streams & Tasks, `MERGE`, Time Travel and `UNDROP`, zero-copy cloning, transient tables, Apache Iceberg tables, Snowsight dashboards, Snowflake CLI, Marketplace partner setup

**Data modeling:** star schema, grain, surrogate keys, SCD Type 2 with point-in-time joins, role-playing date dimension, accumulating snapshot fact, degenerate dimensions, bus matrix, medallion layers (raw → staging → marts)

**dbt:** sources, staging / intermediate / marts layers, snapshots, seeds, Jinja and `ref()`, materializations, generic and singular tests, test severity, `dbt_utils`, variables, analyses, docs and lineage

**Infrastructure as code:** Terraform (Snowflake provider): warehouses, databases, schemas, roles, grants, saved plans, drift detection, importing existing resources

**CI and team workflow:** GitHub Actions running `dbt build` and Terraform checks on every pull request, a dedicated CI service user, GitHub secrets, branch → pull request → merge workflow

**Ingestion and portability:** Fivetran (Google Sheets → Snowflake), Parquet export, DuckDB

**Python:** data profiling and quality checks in Jupyter, Snowflake connector, build script for the DuckDB copy

---

## Data quality

- **98 dbt steps on every pull request:** 4 seeds, 12 views, 8 tables, 3 snapshots, 71 tests
- Result: `PASS=96 WARN=2 ERROR=0`
- Both warnings are known source-data issues, kept visible on purpose: 3 payments with an undefined type, and 1 order with no payment
- Every load is reconciled: row counts match source files, and the DuckDB copy matches Snowflake table by table

CI catching a real data issue (an order with no payment) before it reached `main`:

![CI run](docs/images/ci_run.png)

---

## Project structure

```
├── .github/workflows/ci.yml   # CI: dbt build + Terraform fmt/validate on every PR
├── notebooks/                 # Data profiling and raw data quality checks
├── olist_dbt/                 # dbt project: staging, intermediate, snapshots, marts, tests, analyses
├── sql/                       # Snowflake setup, Streams & Tasks, Time Travel, roles, Iceberg, Parquet export
├── src/                       # Snowflake connection, DuckDB build script
├── terraform/                 # Snowflake infrastructure as code
└── docs/images/               # Screenshots used in this README
```

---

## How to run

**Full pipeline (needs a Snowflake account):**
1. Run `sql/01_setup_raw.sql` in Snowflake to create the warehouse, database and RAW tables, and load the Olist CSVs
2. Configure a dbt profile for Snowflake (key-pair auth), then:
   ```bash
   cd olist_dbt
   dbt deps
   dbt build
   ```

**Local copy (no Snowflake needed):** export the marts to Parquet with `sql/06_export_parquet.sql`, place the files in `data/export/`, then run `python src/build_duckdb.py` to build `data/olist.duckdb`.

---

## What I'd improve next

- A production target: dbt builds into a separate database with a dedicated transformer role, and analysts read only production tables
- Compare actual delivery days against the operations team's targets by state
- Slim CI: build and test only the models changed in a pull request
- Branch protection so a failing check blocks the merge

---

**Data:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (CC BY-NC-SA 4.0)