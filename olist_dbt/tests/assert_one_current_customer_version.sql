-- Fails if any customer has more than one current version in dim_customer
select
    customer_unique_id,
    count(*) as current_versions
from {{ ref('dim_customer') }}
where is_current
group by customer_unique_id
having count(*) > 1
