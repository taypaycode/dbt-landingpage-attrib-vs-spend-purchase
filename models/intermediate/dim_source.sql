-- models/intermediate/dim_source.sql
-- Traffic source dimension with category and platform grouping.

{{
  config(
    materialized='table',
    tags=['dimension', 'conformed']
  )
}}

with all_source_keys as (
  select distinct source_key from {{ ref('fact_orders_daily') }} where source_key is not null
  union distinct
  select distinct source_key from {{ ref('fact_pageviews_daily') }} where source_key is not null
),

source_examples as (
  select
    {{ source_key('mainattribution.source') }} as source_key,
    any_value({{ clean_str('mainattribution.source') }}) as source_norm,
    count(distinct mainattribution.source) as source_variants
  from {{ source('raw_marketing', 'anytrack_purchase') }}
  where mainattribution.source is not null
  group by 1
  union all
  select
    {{ source_key('mainattribution.source') }} as source_key,
    any_value({{ clean_str('mainattribution.source') }}) as source_norm,
    count(distinct mainattribution.source) as source_variants
  from {{ source('raw_marketing', 'anytrack_advpageview') }}
  where mainattribution.source is not null
  group by 1
),

consolidated as (
  select
    source_key,
    any_value(source_norm) as source_norm,
    sum(source_variants) as total_variants
  from source_examples
  group by 1
)

select
  k.source_key,
  coalesce(c.source_norm, '(unknown)') as source_norm,
  coalesce(c.total_variants, 0) as source_variants,
  case
    when coalesce(c.source_norm, '') like '%cfm%' then 'Facebook CFM'
    when coalesce(c.source_norm, '') like '%facebook%' or coalesce(c.source_norm, '') like '%fb%' then 'Facebook'
    when coalesce(c.source_norm, '') like '%google%' or coalesce(c.source_norm, '') like '%goog%' then 'Google'
    when coalesce(c.source_norm, '') like '%tiktok%' or coalesce(c.source_norm, '') like '%tt%' then 'TikTok'
    when coalesce(c.source_norm, '') like '%instagram%' or coalesce(c.source_norm, '') like '%ig%' then 'Instagram'
    when coalesce(c.source_norm, '') like '%email%' or coalesce(c.source_norm, '') like '%mail%' then 'Email'
    when coalesce(c.source_norm, '') like '%organic%' or coalesce(c.source_norm, '') like '%direct%' then 'Organic'
    when coalesce(c.source_norm, '') = '' or c.source_norm is null then 'Unknown'
    else 'Other Paid'
  end as source_category,
  case
    when coalesce(c.source_norm, '') like '%cfm%' or coalesce(c.source_norm, '') like '%facebook%' or coalesce(c.source_norm, '') like '%fb%'
      or coalesce(c.source_norm, '') like '%instagram%' or coalesce(c.source_norm, '') like '%ig%' then 'Meta'
    when coalesce(c.source_norm, '') like '%google%' or coalesce(c.source_norm, '') like '%goog%'
      or coalesce(c.source_norm, '') like '%youtube%' or coalesce(c.source_norm, '') like '%yt%' then 'Google'
    when coalesce(c.source_norm, '') like '%tiktok%' or coalesce(c.source_norm, '') like '%tt%' then 'ByteDance'
    when coalesce(c.source_norm, '') like '%email%' or coalesce(c.source_norm, '') like '%mail%'
      or coalesce(c.source_norm, '') like '%organic%' or coalesce(c.source_norm, '') like '%direct%' then 'Owned'
    when coalesce(c.source_norm, '') = '' or c.source_norm is null then 'Unknown'
    else 'Other'
  end as platform_group
from all_source_keys k
left join consolidated c using (source_key)
order by k.source_key
