with snap as (

    select * from {{ ref('snap_products') }}

),

translation as (

    select * from {{ ref('stg_category_translation') }}

)

select
    s.dbt_scd_id                                  as product_sk,
    s.product_id,
    coalesce(s.category_name_pt, 'unknown')       as category_name_pt,
    coalesce(t.category_name_en, 'unknown')       as category_name_en,
    s.weight_g,
    s.length_cm,
    s.height_cm,
    s.width_cm,
    s.photos_qty,
    case
        when row_number() over (partition by s.product_id order by s.dbt_valid_from) = 1
        then cast('1900-01-01' as timestamp_ntz)
        else s.dbt_valid_from
    end                                           as valid_from,
    s.dbt_valid_to                                as valid_to,
    s.dbt_valid_to = to_date('9999-12-31')        as is_current
from snap as s
left join translation as t
  on t.category_name_pt = s.category_name_pt
