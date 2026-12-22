# SCD Type 2 Analytics (dbt Core + DuckDB)

Local, zero-cost analytics engineering project demonstrating SCD Type 2 history tracking and point-in-time fact joins.

## Stack
- Python 3.12 (`venv`), `dbt-core`, `dbt-duckdb`, `duckdb`, `pandas`

## Pipeline Flow
1. `seeds/customers_raw.csv`, `seeds/orders_raw.csv` -> `dbt seed --profiles-dir .`
2. `snapshots/snap_customers.sql` (`check` strategy on `city`, `plan`) -> `dbt snapshot --profiles-dir .`
3. `models/dim_customers_scd2.sql` (surrogate key, `valid_from`, `valid_to`, `is_current`)
4. `models/fct_orders_enriched.sql` (range join on `order_ts >= valid_from AND order_ts < valid_to`)
5. `dbt run --profiles-dir .` & `dbt test --profiles-dir .`

## Key Engineering Notes
- Keep `profiles.yml`, `data/`, `logs/`, `.user.yml`, and `venv/` out of Git.
- `dbt snapshot` records execution-time validity windows (`dbt_valid_from` / `dbt_valid_to`), so test order timestamps must align with snapshot windows.