-- Business rule: every order should have at least one payment.
-- Known data issue: 1 Olist order has no payment in the source data.
-- We can't fix the source, so this is a WARNING, not an error.
{{ config(severity = 'warn') }}

select o.order_id
from {{ ref('stg_orders') }} o
left join {{ ref('stg_order_payments') }} p
  on o.order_id = p.order_id
where p.order_id is null