with source as (

    select
        product_category_name,
        product_category_name_english
    from {{ source('raw', 'category_translation') }}

),

fixes as (

    select
        product_category_name,
        product_category_name_english
    from {{ ref('category_translation_fixes') }}

),

combined as (

    select * from source
    union all
    select * from fixes

)

select
    trim(product_category_name)            as category_name_pt,
    trim(product_category_name_english)    as category_name_en
from combined