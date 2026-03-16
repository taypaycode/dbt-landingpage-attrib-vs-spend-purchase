-- models/staging/stg_ad_insights.sql
-- Unified Facebook ad insights for spend facts. Prefer ad_insights_unified if present.

{{
  config(
    materialized='view',
    tags=['staging', 'facebook']
  )
}}

with raw as (
  select
    date(date_start) as date_key,
    account_name,
    campaign_name,
    ad_name,
    coalesce(spend, 0) as spend,
    coalesce(impressions, 0) as impressions,
    coalesce(clicks, 0) as clicks
  from {{ source('raw_marketing', 'ad_insights') }}
  where date(date_start) >= '{{ var("min_date", "2023-01-01") }}'
)

select
  date_key,
  account_name,
  campaign_name,
  ad_name,
  spend,
  impressions,
  clicks,
  {{ campaign_key("campaign_name") }} as campaign_key,
  {{ ad_name_key("ad_name") }} as ad_name_key
from raw
