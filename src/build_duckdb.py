"""Build a local DuckDB copy of the star schema from the exported Parquet files.

Run from the project root:  python src/build_duckdb.py
Input:  data/export/*.parquet  (downloaded from the Snowflake stage)
Output: data/olist.duckdb
"""
from pathlib import Path

import duckdb

ROOT = Path(__file__).resolve().parents[1]
EXPORT_DIR = ROOT / "data" / "export"
DB_PATH = ROOT / "data" / "olist.duckdb"

TABLES = [
    "dim_customer",
    "dim_seller",
    "dim_product",
    "dim_date",
    "fact_order_items",
    "fact_payments",
    "fact_reviews",
    "fact_order_fulfillment",
    "delivery_targets",
]


def main() -> None:
    missing = [t for t in TABLES if not (EXPORT_DIR / f"{t}.parquet").exists()]
    if missing:
        raise SystemExit(f"Missing Parquet files: {missing}. Download them from the stage first.")

    con = duckdb.connect(str(DB_PATH))
    print(f"Building {DB_PATH.relative_to(ROOT)}")
    for table in TABLES:
        parquet_file = EXPORT_DIR / f"{table}.parquet"
        con.execute(f"CREATE OR REPLACE TABLE {table} AS SELECT * FROM read_parquet('{parquet_file}')")
        rows = con.execute(f"SELECT COUNT(*) FROM {table}").fetchall()[0][0]
        print(f"  {table:<24} {rows:>8,} rows")
    con.close()
    print("Done.")


if __name__ == "__main__":
    main()