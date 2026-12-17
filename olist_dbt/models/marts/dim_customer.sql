select
    dbt_scd_id                                   as customer_sk,
    customer_unique_id,
    zip_code_prefix,
    city,
    state,
    dbt_valid_from                               as valid_from,
    dbt_valid_to                                 as valid_to,
    dbt_valid_to = to_date('9999-12-31')         as is_current
from {{ ref('snap_customers') }}