with customers_with_orders as (

    select
        c.customer_unique_id,
        c.zip_code_prefix,
        c.city,
        c.state,
        o.purchased_at
    from {{ ref('stg_customers') }} as c
    join {{ ref('stg_orders') }}    as o
      on o.customer_id = c.customer_id

),

ranked as (

    select
        *,
        row_number() over (
            partition by customer_unique_id
            order by purchased_at desc, zip_code_prefix
        ) as row_num
    from customers_with_orders

)

select
    customer_unique_id,
    zip_code_prefix,
    city,
    state,
    purchased_at as last_order_at
from ranked
where row_num = 1