-- models/intermediate/fact_fb_spend_daily.sql
-- Daily Facebook ad spend by date, campaign, ad.

{{
  config(
    materialized='table',
    tags=['fact', 'facebook'],
    partition_by={'field': 'date_key', 'data_type': 'date'},
    cluster_by=['campaign_key', 'ad_name_key']
  )
}}

select
  date_key,
  campaign_key,
  ad_name_key,
  sum(spend) as spend,
  sum(impressions) as impressions,
  sum(clicks) as clicks
from {{ ref('stg_ad_insights') }}
group by 1, 2, 3
