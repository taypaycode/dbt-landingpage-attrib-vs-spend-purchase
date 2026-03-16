-- models/staging/stg_purchases.sql
-- Purchase events with normalized keys for fact_orders_daily.
-- Filters to Facebook-attributed only; uses macros for key generation.

{{
  config(
    materialized='view',
    tags=['staging', 'orders']
  )
}}

with purchase as (
  select
    date(timestamp(eventtime), 'America/New_York') as date_key,
    landing_page_path,
    mainattribution.source as attribution_source,
    mainattribution.campaign as attribution_campaign,
    mainattribution.term as attribution_term,
    customparams.utm_campaign as utm_campaign,
    safe_cast(eventvalue as float64) as revenue_usd
  from {{ source('raw_marketing', 'anytrack_purchase') }}
  where date(timestamp(eventtime), 'America/New_York') >= '{{ var("min_date", "2023-01-01") }}'
    and (
      lower(coalesce(mainattribution.source, '')) in ('facebook', 'fb', 'ig')
      or mainattribution.source like 'arei_%_fb'
      or regexp_contains(coalesce(location, ''), r'&fbclid|utm_source=fb|utm_source=facebook')
    )
),

with_keys as (
  select
    date_key,
    {{ lp_key('landing_page_path') }} as lp_key,
    {{ source_key(source_map('attribution_source', 'landing_page_path')) }} as source_key,
    {{ campaign_key(extract_campaign_id('null', 'attribution_campaign', 'utm_campaign')) }} as campaign_key,
    {{ ad_name_key('attribution_term') }} as ad_name_key,
    revenue_usd
  from purchase
)

select
  date_key,
  lp_key,
  source_key,
  campaign_key,
  ad_name_key,
  sum(revenue_usd) as revenue_usd,
  count(*) as units
from with_keys
group by 1, 2, 3, 4, 5
