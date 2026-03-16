-- models/intermediate/dim_campaign.sql
-- Campaign dimension from spend and orders.

{{
  config(
    materialized='table',
    tags=['dimension', 'conformed']
  )
}}

with all_campaign_keys as (
  select distinct campaign_key from {{ ref('fact_fb_spend_daily') }} where campaign_key is not null
  union distinct
  select distinct campaign_key from {{ ref('fact_orders_daily') }} where campaign_key is not null
),

fb_examples as (
  select
    {{ campaign_key('campaign_name') }} as campaign_key,
    any_value(campaign_name) as campaign_name,
    any_value(campaign_name) as sample_campaign_id,
    count(distinct ad_name) as unique_ads,
    count(*) as total_records
  from {{ ref('stg_ad_insights') }}
  group by 1
),

at_examples as (
  select
    {{ campaign_key(extract_campaign_id('null', 'mainattribution.campaign', 'customparams.utm_campaign')) }} as campaign_key,
    any_value(customparams.utm_campaign) as campaign_name,
    any_value(coalesce(mainattribution.campaign, customparams.utm_campaign)) as sample_campaign_id,
    0 as unique_ads,
    count(*) as total_records
  from {{ source('raw_marketing', 'anytrack_purchase') }}
  where mainattribution.campaign is not null or customparams.utm_campaign is not null
  group by 1
),

combined as (
  select * from fb_examples
  union all
  select * from at_examples
),

consolidated as (
  select
    campaign_key,
    any_value(campaign_name) as campaign_name,
    any_value(sample_campaign_id) as sample_campaign_id,
    sum(unique_ads) as total_unique_ads,
    sum(total_records) as total_records
  from combined
  group by 1
)

select
  k.campaign_key,
  coalesce(c.campaign_name, '(unknown)') as campaign_name,
  coalesce(c.sample_campaign_id, '(unknown)') as sample_campaign_id,
  coalesce(c.total_unique_ads, 0) as total_unique_ads,
  coalesce(c.total_records, 0) as total_records
from all_campaign_keys k
left join consolidated c using (campaign_key)
order by k.campaign_key
