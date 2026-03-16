-- macros/surrogate_keys.sql
-- Replaces BQ UDFs for consistent key generation across staging/dims/facts.
-- Wpromote: override per client if key logic differs.

{% macro lp_norm(p) %}
  lower(regexp_replace(trim({{ p }}), r'^/+|/+$', ''))
{% endmacro %}

{% macro lp_canon(p) %}
  regexp_replace({{ lp_norm(p) }}, r'(?:-\d+)+$', '')
{% endmacro %}

{% macro lp_key(p) %}
  coalesce(cast(abs(farm_fingerprint(nullif({{ lp_canon(p) }}, ''))) as int64), 0)
{% endmacro %}

{% macro clean_str(s) %}
  nullif(lower(trim({{ s }})), '')
{% endmacro %}

{% macro source_key(s) %}
  coalesce(cast(abs(farm_fingerprint({{ clean_str(s) }})) as int64), 0)
{% endmacro %}

{% macro campaign_key(campaign_id) %}
  coalesce(cast(abs(farm_fingerprint(nullif(trim({{ campaign_id }}), ''))) as int64), 0)
{% endmacro %}

{% macro ad_name_key(ad_name) %}
  coalesce(cast(abs(farm_fingerprint(nullif(trim({{ ad_name }}), ''))) as int64), 0)
{% endmacro %}

{% macro extract_campaign_id(fb_campaign_id, anytrack_campaign, utm_campaign) %}
  coalesce(
    nullif(trim({{ fb_campaign_id }}), ''),
    nullif(trim({{ anytrack_campaign }}), ''),
    nullif(trim({{ utm_campaign }}), '')
  )
{% endmacro %}
