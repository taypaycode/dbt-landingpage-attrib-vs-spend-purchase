-- models/intermediate/fact_orders_daily.sql
-- Daily order facts by date, landing page, source, campaign, ad. Facebook-attributed only.

{{
  config(
    materialized='table',
    tags=['fact', 'orders'],
    partition_by={'field': 'date_key', 'data_type': 'date'},
    cluster_by=['lp_key', 'source_key', 'campaign_key', 'ad_name_key']
  )
}}

select
  date_key,
  lp_key,
  source_key,
  campaign_key,
  ad_name_key,
  revenue_usd,
  units
from {{ ref('stg_purchases') }}
