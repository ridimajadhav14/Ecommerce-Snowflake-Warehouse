with source as (

    select * from {{ source('raw', 'order_payments') }}

),

renamed as (

    select
        order_id,
        try_to_number(payment_sequential)       as payment_sequential,
        lower(trim(payment_type))               as payment_type,
        try_to_number(payment_installments)     as payment_installments,
        try_to_decimal(payment_value, 10, 2)    as payment_value

    from source

)

select * from renamed