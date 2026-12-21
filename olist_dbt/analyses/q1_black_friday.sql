-- Q1: Daily orders and sales around Black Friday 2017
select
    d.full_date,
    d.day_name,
    d.is_black_friday,
    count(distinct f.order_id)     as orders,
    sum(f.item_total)              as sales
from {{ ref('fact_order_items') }} as f
join {{ ref('dim_date') }}         as d
  on d.date_key = f.order_date_key
where d.full_date between '2017-11-17' and '2017-11-30'
group by 1, 2, 3
order by 1