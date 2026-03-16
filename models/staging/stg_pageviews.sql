-- models/staging/stg_pageviews.sql
-- Pageview events with keys for fact_pageviews_daily.

{{
  config(
    materialized='view',
    tags=['staging', 'pageviews']
  )
}}

with pv as (
  select
    date(timestamp(eventtime), 'America/New_York') as date_key,
    landing_page_path,
    mainattribution.source as attribution_source,
    mainattribution.campaign as attribution_campaign,
    customparams.utm_campaign as utm_campaign
  from {{ source('raw_marketing', 'anytrack_advpageview') }}
  where date(timestamp(eventtime), 'America/New_York') >= '{{ var("min_date", "2023-01-01") }}'
),

with_keys as (
  select
    date_key,
    {{ lp_key('landing_page_path') }} as lp_key,
    {{ source_key(source_map('attribution_source', 'landing_page_path')) }} as source_key,
    {{ campaign_key(extract_campaign_id('null', 'attribution_campaign', 'utm_campaign')) }} as campaign_key
  from pv
)

select
  date_key,
  lp_key,
  source_key,
  campaign_key,
  count(*) as pageviews
from with_keys
group by 1, 2, 3, 4
