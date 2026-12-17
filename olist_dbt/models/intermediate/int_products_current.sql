with base as (

    select * from {{ ref('stg_products') }}

),

changes as (

    select * from {{ ref('simulated_product_changes') }}

)

select
    b.product_id,
    coalesce(c.new_category_name_pt, b.category_name_pt) as category_name_pt,
    b.name_length,
    b.description_length,
    b.photos_qty,
    b.weight_g,
    b.length_cm,
    b.height_cm,
    b.width_cm
from base as b
left join changes as c
  on  c.product_id = b.product_id
  and {{ var('simulate_changes', false) }}