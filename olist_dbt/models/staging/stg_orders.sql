with source as (

    select * from {{ source('raw', 'orders') }}

),

renamed as (

    select
        order_id,
        customer_id,
        lower(trim(order_status))                              as order_status,
        try_to_timestamp(order_purchase_timestamp)             as purchased_at,
        try_to_timestamp(order_approved_at)                    as approved_at,
        try_to_timestamp(order_delivered_carrier_date)         as shipped_at,
        try_to_timestamp(order_delivered_customer_date)        as delivered_at,
        try_to_timestamp(order_estimated_delivery_date)::date  as estimated_delivery_date

    from source

)

select * from renamed