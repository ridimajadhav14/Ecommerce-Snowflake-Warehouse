-- Q3: Freight cost and delivery time by customer state (state at time of order)
with freight as (

    select
        c.state,
        count(distinct f.order_id)   as orders,
        sum(f.freight_value)         as freight,
        sum(f.price)                 as price
    from {{ ref('fact_order_items') }} as f
    join {{ ref('dim_customer') }}     as c
      on c.customer_sk = f.customer_sk
    group by 1

),

delivery as (

    select
        c.state,
        avg(f.days_to_deliver)       as avg_days_to_deliver,
        avg(iff(f.is_late, 1, 0))    as late_rate
    from {{ ref('fact_order_fulfillment') }} as f
    join {{ ref('dim_customer') }}           as c
      on c.customer_sk = f.customer_sk
    where f.delivered_at is not null
    group by 1

)

select
    fr.state,
    fr.orders,
    round(100 * fr.freight / fr.price, 1)    as freight_pct_of_price,
    round(d.avg_days_to_deliver, 1)          as avg_days_to_deliver,
    round(100 * d.late_rate, 1)              as late_pct
from freight  as fr
join delivery as d
  on d.state = fr.state
order by avg_days_to_deliver desc