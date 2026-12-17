with source as (

    select * from {{ source('raw', 'order_reviews') }}

),

renamed as (

    select
        review_id,
        order_id,
        try_to_number(review_score)                   as review_score,
        nullif(trim(review_comment_title), '')        as review_title,
        nullif(trim(review_comment_message), '')      as review_message,
        try_to_timestamp(review_creation_date)        as review_created_at,
        try_to_timestamp(review_answer_timestamp)     as review_answered_at

    from source

)

select * from renamed