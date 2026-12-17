with source as (

    select * from {{ source('raw', 'sellers') }}

),

renamed as (

    select
        seller_id,
        trim(seller_zip_code_prefix)    as zip_code_prefix,
        lower(trim(seller_city))        as city,
        upper(trim(seller_state))       as state

    from source

)

select * from renamed