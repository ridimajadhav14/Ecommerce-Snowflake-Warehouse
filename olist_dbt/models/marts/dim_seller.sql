select
    dbt_scd_id                                   as seller_sk,
    seller_id,
    zip_code_prefix,
    city,
    state,
    dbt_valid_from                               as valid_from,
    dbt_valid_to                                 as valid_to,
    dbt_valid_to = to_date('9999-12-31')         as is_current
from {{ ref('snap_sellers') }}