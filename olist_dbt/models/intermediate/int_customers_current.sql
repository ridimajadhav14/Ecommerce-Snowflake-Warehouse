with base as (

    select * from {{ ref('int_customers_latest') }}

),

changes as (

    select * from {{ ref('simulated_customer_changes') }}

)

select
    b.customer_unique_id,
    coalesce(to_varchar(c.new_zip_code_prefix), b.zip_code_prefix) as zip_code_prefix,
    coalesce(c.new_city,  b.city)                                   as city,
    coalesce(c.new_state, b.state)                                  as state
from base as b
left join changes as c
  on  c.customer_unique_id = b.customer_unique_id
  and {{ var('simulate_changes', false) }}