-- snapshots/snap_campaigns.sql
-- SCD Type 2 snapshot of ad insights for historical spend/performance.
-- Run dbt snapshot to capture changes; useful for trend and audit.

{{
  config(
    target_schema=var('silver_dataset'),
    unique_key='id',
    strategy='timestamp',
    updated_at='date_start',
    invalidate_hard_deletes=True
  )
}}

select
  concat(coalesce(account_name, ''), '|', coalesce(campaign_name, ''), '|', coalesce(ad_name, ''), '|', cast(date_start as string)) as id,
  date_start,
  account_name,
  campaign_name,
  ad_name,
  spend,
  impressions,
  clicks
from {{ source('raw_marketing', 'ad_insights') }}
where date(date_start) >= '{{ var("min_date", "2023-01-01") }}'
