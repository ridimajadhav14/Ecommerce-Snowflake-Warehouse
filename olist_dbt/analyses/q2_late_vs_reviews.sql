-- Q2: Review scores by how late (or early) the order arrived
select
    case
        when f.days_late <= 0  then '1. on time or early'
        when f.days_late <= 3  then '2. 1-3 days late'
        when f.days_late <= 7  then '3. 4-7 days late'
        else                        '4. 8+ days late'
    end                                                 as delivery_bucket,
    count(*)                                            as reviews,
    round(avg(r.review_score), 2)                       as avg_score,
    round(100 * avg(iff(r.review_score = 1, 1, 0)), 1)  as pct_1_star
from {{ ref('fact_reviews') }}           as r
join {{ ref('fact_order_fulfillment') }} as f
  on f.order_id = r.order_id
where f.delivered_at is not null
group by 1
order by 1