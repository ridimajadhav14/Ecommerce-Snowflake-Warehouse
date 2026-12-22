-- Business rule: every order should have at least one payment.
-- The test FAILS if this query returns any rows.
select o.order_id
from {{ ref('stg_orders') }} o
left join {{ ref('stg_order_payments') }} p
  on o.order_id = p.order_id
where p.order_id is null