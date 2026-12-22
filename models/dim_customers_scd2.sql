{{ config(materialized='table') }}

select
    dbt_scd_id as customer_sk,
    customer_id,
    full_name,
    city,
    plan,
    dbt_valid_from as valid_from,
    coalesce(dbt_valid_to, timestamp '9999-12-31 23:59:59') as valid_to,
    case when dbt_valid_to is null then true else false end as is_current,
    updated_at as source_updated_at
from {{ ref('snap_customers') }}