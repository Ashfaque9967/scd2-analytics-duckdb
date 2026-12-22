# Architecture

## Layers & Grain
- **Seeds (`main.customers_raw`, `main.orders_raw`):** Raw local CSV inputs. Grain: 1 row per `customer_id` (latest state), 1 row per `order_id`.
- **Snapshot (`snapshots.snap_customers`):** SCD Type 2 history (`check` strategy on `city`, `plan`). Grain: 1 row per customer version.
- **Dimension (`main.dim_customers_scd2`):** Analytics-ready SCD2 view/table with `customer_sk`, `valid_from`, `valid_to`, and `is_current`.
- **Fact (`main.fct_orders_enriched`):** Point-in-time enriched orders. Grain: 1 row per `order_id`.

## Join & History Rules
- `fct_orders_enriched` joins on `customer_id` and `order_ts >= valid_from AND order_ts < valid_to` to avoid `is_current` rewrite bias and fan-out.
- Tests enforce `customer_sk` uniqueness/not-null, `is_current` not-null, at most one current row per `customer_id`, and `order_id` uniqueness/not-null.

## Failure Modes Hit & Guardrails
- **Python runtime mismatch:** `dbt-core` broke on Python 3.15 (`mashumaro`); pinned `venv` to Python 3.12.10.
- **Missing parent dir:** DuckDB requires `data/gold/` to exist before first connection.
- **Git hygiene:** Excluded `venv/`, `data/`, `logs/`, `.user.yml`, and `profiles.yml`.
- **Event vs snapshot time:** `dbt snapshot` sets `dbt_valid_from` at execution time, so synthetic `order_ts` values must fall inside snapshot validity windows.