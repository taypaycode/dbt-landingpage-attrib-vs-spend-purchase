-- models/intermediate/dim_date.sql
-- Date dimension for reporting. Conformed dimension across marts.

{{
  config(
    materialized='table',
    tags=['dimension', 'conformed']
  )
}}

select
  d as date_key,
  extract(year from d) as year,
  extract(month from d) as month,
  extract(day from d) as day_of_month,
  extract(dayofweek from d) as dow,
  extract(dayofyear from d) as day_of_year,
  extract(week from d) as week_of_year,
  extract(quarter from d) as quarter,
  format_date('%Y-%m', d) as yyyymm,
  format_date('%Y-Q%Q', d) as yyyy_quarter,
  format_date('%A', d) as day_name,
  format_date('%B', d) as month_name,
  case when extract(dayofweek from d) in (1, 7) then 'Weekend' else 'Weekday' end as weekend_flag,
  case when extract(month from d) >= 10 then extract(year from d) + 1 else extract(year from d) end as fiscal_year
from unnest(generate_date_array(date '2022-01-01', date '2030-12-31')) as d
