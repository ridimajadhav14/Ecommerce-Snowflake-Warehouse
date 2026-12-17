with spine as (

    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="to_date('2016-01-01')",
        end_date="to_date('2019-01-01')"
    ) }}

)

select
    to_number(to_char(date_day, 'YYYYMMDD'))     as date_key,
    date_day::date                               as full_date,
    dayname(date_day)                            as day_name,
    dayofweekiso(date_day) in (6, 7)             as is_weekend,
    monthname(date_day)                          as month_name,
    month(date_day)                              as month_num,
    quarter(date_day)                            as quarter,
    year(date_day)                               as year,
    date_day::date in (
        to_date('2016-11-25'),
        to_date('2017-11-24'),
        to_date('2018-11-23')
    )                                            as is_black_friday
from spine