with orders as (

    select * from {{ ref('stg_orders') }}

),

customers as (

    select customer_id, customer_unique_id from {{ ref('stg_customers') }}

),

items as (

    select
        order_id,
        count(*)                         as items_count,
        sum(price + freight_value)       as order_value
    from {{ ref('stg_order_items') }}
    group by order_id

)

select
    o.order_id,
    dc.customer_sk,
    o.order_status,
    to_number(to_char(o.purchased_at, 'YYYYMMDD'))                  as purchase_date_key,
    o.purchased_at,
    o.approved_at,
    o.shipped_at,
    o.delivered_at,
    o.estimated_delivery_date,
    datediff('hour', o.purchased_at, o.approved_at)                 as hours_to_approve,
    datediff('day',  o.purchased_at, o.shipped_at)                  as days_to_ship,
    datediff('day',  o.purchased_at, o.delivered_at)                as days_to_deliver,
    datediff('day',  o.estimated_delivery_date, o.delivered_at::date) as days_late,
    o.delivered_at::date > o.estimated_delivery_date                as is_late,
    i.order_id is not null                                          as has_items,
    coalesce(i.items_count, 0)                                      as items_count,
    coalesce(i.order_value, 0)                                      as order_value
from orders as o
join customers as c on c.customer_id = o.customer_id
left join items as i on i.order_id = o.order_id
left join {{ ref('dim_customer') }} as dc
       on dc.customer_unique_id = c.customer_unique_id
      and o.purchased_at >= dc.valid_from
      and o.purchased_at <  dc.valid_to