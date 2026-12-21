select
    dbt_scd_id                                   as seller_sk,
    seller_id,
    zip_code_prefix,
    city,
    state,
    case
        when row_number() over (partition by seller_id order by dbt_valid_from) = 1
        then cast('1900-01-01' as timestamp_ntz)
        else dbt_valid_from
    end                                          as valid_from,
    dbt_valid_to                                 as valid_to,
    dbt_valid_to = to_date('9999-12-31')         as is_current
from {{ ref('snap_sellers') }}
