{{ config(materialized='table') }}

select
    o.order_id,
    o.customer_id,
    o.order_ts,
    o.amount_inr,
    d.customer_sk,
    d.city as city_at_order_time,
    d.plan as plan_at_order_time
from {{ ref('orders_raw') }} as o
left join {{ ref('dim_customers_scd2') }} as d
    on o.customer_id = d.customer_id
   and o.order_ts >= d.valid_from
   and o.order_ts < d.valid_to