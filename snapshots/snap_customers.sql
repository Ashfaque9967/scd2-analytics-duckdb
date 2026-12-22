{% snapshot snap_customers %}

{{
    config(
      target_schema='snapshots',
      unique_key='customer_id',
      strategy='check',
      check_cols=['city', 'plan']
    )
}}

select
    customer_id,
    full_name,
    city,
    plan,
    updated_at
from {{ ref('customers_raw') }}

{% endsnapshot %}