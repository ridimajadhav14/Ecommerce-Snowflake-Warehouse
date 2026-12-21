with payments as (

    select * from {{ ref('stg_order_payments') }}

),

orders as (

    select * from {{ ref('stg_orders') }}

),

customers as (

    select customer_id, customer_unique_id from {{ ref('stg_customers') }}

)

select
    p.order_id,
    p.payment_sequential,
    to_number(to_char(o.purchased_at, 'YYYYMMDD'))   as order_date_key,
    dc.customer_sk,
    p.payment_type,
    p.payment_installments,
    p.payment_value
from payments as p
join orders    as o on o.order_id    = p.order_id
join customers as c on c.customer_id = o.customer_id
left join {{ ref('dim_customer') }} as dc
       on dc.customer_unique_id = c.customer_unique_id
      and o.purchased_at >= dc.valid_from
      and o.purchased_at <  dc.valid_to