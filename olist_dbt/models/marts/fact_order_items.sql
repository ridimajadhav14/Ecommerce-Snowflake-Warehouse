with items as (

    select * from {{ ref('stg_order_items') }}

),

orders as (

    select * from {{ ref('stg_orders') }}

),

customers as (

    select customer_id, customer_unique_id from {{ ref('stg_customers') }}

)

select
    i.order_id,
    i.order_item_id,
    to_number(to_char(o.purchased_at, 'YYYYMMDD'))   as order_date_key,
    dc.customer_sk,
    dp.product_sk,
    ds.seller_sk,
    o.order_status,
    o.purchased_at,
    i.price,
    i.freight_value,
    i.price + i.freight_value                         as item_total
from items as i
join orders    as o on o.order_id    = i.order_id
join customers as c on c.customer_id = o.customer_id
left join {{ ref('dim_customer') }} as dc
       on dc.customer_unique_id = c.customer_unique_id
      and o.purchased_at >= dc.valid_from
      and o.purchased_at <  dc.valid_to
left join {{ ref('dim_product') }} as dp
       on dp.product_id = i.product_id
      and o.purchased_at >= dp.valid_from
      and o.purchased_at <  dp.valid_to
left join {{ ref('dim_seller') }} as ds
       on ds.seller_id = i.seller_id
      and o.purchased_at >= ds.valid_from
      and o.purchased_at <  ds.valid_to