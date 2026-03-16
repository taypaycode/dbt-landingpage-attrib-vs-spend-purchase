-- models/marts/mart_orders.sql
-- Orders mart: revenue by date, landing page, source, campaign. BI-ready.

{{
  config(
    materialized='table',
    tags=['mart', 'orders']
  )
}}

select
  f.date_key,
  dd.year,
  dd.month,
  dd.yyyymm,
  dd.quarter,
  dd.day_name,
  dd.weekend_flag,
  dl.lp_path_canon as landing_page_canonical,
  dl.lp_path_norm as landing_page_normalized,
  dl.path_variants,
  ds.source_norm,
  ds.source_category,
  ds.platform_group,
  dc.campaign_name,
  f.revenue_usd,
  f.units,
  safe_divide(f.revenue_usd, f.units) as revenue_per_unit
from {{ ref('fact_orders_daily') }} f
left join {{ ref('dim_date') }} dd on f.date_key = dd.date_key
left join {{ ref('dim_landing_page') }} dl on f.lp_key = dl.lp_key
left join {{ ref('dim_source') }} ds on f.source_key = ds.source_key
left join {{ ref('dim_campaign') }} dc on f.campaign_key = dc.campaign_key
