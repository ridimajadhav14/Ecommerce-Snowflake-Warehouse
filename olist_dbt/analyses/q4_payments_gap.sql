-- Q4: Do customers pay more than the order value, and does it grow with installments?
with paid as (

    select
        order_id,
        sum(payment_value)          as total_paid,
        max(payment_installments)   as installments
    from {{ ref('fact_payments') }}
    group by order_id

)

select
    case
        when p.installments <= 1 then '1. paid at once'
        when p.installments <= 3 then '2. 2-3 installments'
        when p.installments <= 6 then '3. 4-6 installments'
        else                          '4. 7+ installments'
    end                                                     as installment_bucket,
    count(*)                                                as orders,
    sum(p.total_paid)                                       as total_paid,
    sum(f.order_value)                                      as order_value,
    round(100 * (sum(p.total_paid) - sum(f.order_value))
              / sum(f.order_value), 2)                      as pct_paid_above_value
from paid as p
join {{ ref('fact_order_fulfillment') }} as f
  on f.order_id = p.order_id
where f.has_items
group by 1
order by 1