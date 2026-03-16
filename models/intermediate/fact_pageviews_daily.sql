-- models/intermediate/fact_pageviews_daily.sql
-- Daily pageview counts by date, landing page, source, campaign.

{{
  config(
    materialized='table',
    tags=['fact', 'pageviews'],
    partition_by={'field': 'date_key', 'data_type': 'date'},
    cluster_by=['lp_key', 'source_key']
  )
}}

select
  date_key,
  lp_key,
  source_key,
  campaign_key,
  sum(pageviews) as pageviews
from {{ ref('stg_pageviews') }}
group by 1, 2, 3, 4
