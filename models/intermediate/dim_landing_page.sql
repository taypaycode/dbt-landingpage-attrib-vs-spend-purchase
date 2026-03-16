-- models/intermediate/dim_landing_page.sql
-- Landing page dimension built from fact keys.

{{
  config(
    materialized='table',
    tags=['dimension', 'conformed']
  )
}}

with all_lp_keys as (
  select distinct lp_key from {{ ref('fact_orders_daily') }} where lp_key is not null
  union distinct
  select distinct lp_key from {{ ref('fact_pageviews_daily') }} where lp_key is not null
),

path_examples as (
  select
    {{ lp_key('landing_page_path') }} as lp_key,
    {{ lp_norm('landing_page_path') }} as lp_path_norm,
    {{ lp_canon('landing_page_path') }} as lp_path_canon,
    count(distinct landing_page_path) as path_variants
  from {{ source('raw_marketing', 'anytrack_purchase') }}
  where landing_page_path is not null and landing_page_path != ''
  group by 1, 2, 3
  union all
  select
    {{ lp_key('landing_page_path') }} as lp_key,
    {{ lp_norm('landing_page_path') }} as lp_path_norm,
    {{ lp_canon('landing_page_path') }} as lp_path_canon,
    count(distinct landing_page_path) as path_variants
  from {{ source('raw_marketing', 'anytrack_advpageview') }}
  where landing_page_path is not null and landing_page_path != ''
  group by 1, 2, 3
),

consolidated as (
  select
    lp_key,
    any_value(lp_path_norm) as lp_path_norm,
    any_value(lp_path_canon) as lp_path_canon,
    sum(path_variants) as path_variants
  from path_examples
  group by 1
)

select
  k.lp_key,
  coalesce(c.lp_path_norm, '(unknown)') as lp_path_norm,
  coalesce(c.lp_path_canon, '(unknown)') as lp_path_canon,
  coalesce(c.path_variants, 0) as path_variants
from all_lp_keys k
left join consolidated c using (lp_key)
order by k.lp_key
