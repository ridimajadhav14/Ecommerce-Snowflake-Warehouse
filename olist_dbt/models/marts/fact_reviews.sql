with reviews as (

    select * from {{ ref('stg_order_reviews') }}

),

orders as (

    select * from {{ ref('stg_orders') }}

),

customers as (

    select customer_id, customer_unique_id from {{ ref('stg_customers') }}

)

select
    r.review_id,
    r.order_id,
    to_number(to_char(o.purchased_at, 'YYYYMMDD'))        as order_date_key,
    to_number(to_char(r.review_created_at, 'YYYYMMDD'))   as review_date_key,
    dc.customer_sk,
    r.review_score,
    r.review_message is not null                          as has_comment,
    datediff('hour', r.review_created_at, r.review_answered_at) as response_hours
from reviews as r
join orders    as o on o.order_id    = r.order_id
join customers as c on c.customer_id = o.customer_id
left join {{ ref('dim_customer') }} as dc
       on dc.customer_unique_id = c.customer_unique_id
      and o.purchased_at >= dc.valid_from
      and o.purchased_at <  dc.valid_to