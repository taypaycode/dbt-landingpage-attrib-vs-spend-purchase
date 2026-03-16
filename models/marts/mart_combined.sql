-- models/marts/mart_combined.sql
-- Cross-channel: orders + pageviews by date/source for attribution views.

{{
  config(
    materialized='table',
    tags=['mart', 'attribution']
  )
}}

with orders as (
  select
    date_key,
    source_key,
    sum(revenue_usd) as revenue_usd,
    sum(units) as units
  from {{ ref('fact_orders_daily') }}
  group by 1, 2
),

pageviews as (
  select
    date_key,
    source_key,
    sum(pageviews) as pageviews
  from {{ ref('fact_pageviews_daily') }}
  group by 1, 2
)

select
  coalesce(o.date_key, p.date_key) as date_key,
  coalesce(o.source_key, p.source_key) as source_key,
  dd.yyyymm,
  ds.source_norm,
  ds.source_category,
  ds.platform_group,
  coalesce(o.revenue_usd, 0) as revenue_usd,
  coalesce(o.units, 0) as units,
  coalesce(p.pageviews, 0) as pageviews
from orders o
full outer join pageviews p on o.date_key = p.date_key and o.source_key = p.source_key
left join {{ ref('dim_date') }} dd on coalesce(o.date_key, p.date_key) = dd.date_key
left join {{ ref('dim_source') }} ds on coalesce(o.source_key, p.source_key) = ds.source_key
