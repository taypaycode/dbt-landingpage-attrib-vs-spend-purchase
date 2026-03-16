-- models/marts/mart_fb_spend.sql
-- Facebook spend mart: spend and performance by date and campaign.

{{
  config(
    materialized='table',
    tags=['mart', 'facebook']
  )
}}

select
  f.date_key,
  dd.year,
  dd.month,
  dd.yyyymm,
  dc.campaign_name,
  f.spend,
  f.impressions,
  f.clicks,
  safe_divide(f.clicks, nullif(f.impressions, 0)) as ctr,
  safe_divide(f.spend, nullif(f.clicks, 0)) as cpc
from {{ ref('fact_fb_spend_daily') }} f
left join {{ ref('dim_date') }} dd on f.date_key = dd.date_key
left join {{ ref('dim_campaign') }} dc on f.campaign_key = dc.campaign_key
