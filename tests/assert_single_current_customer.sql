select
    customer_id,
    count(*) as current_rows
from {{ ref('dim_customers_scd2') }}
where is_current = true
group by customer_id
having count(*) > 1