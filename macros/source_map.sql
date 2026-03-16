-- macros/source_map.sql
-- Maps raw source/account/landing page to canonical source (e.g. arei_yv_pf_fb).
-- Wpromote: replace with seed + join or client-specific macro.

{% macro source_map(acct, lp) %}
  coalesce(
    {{ account_id_to_source(acct) }},
    case lower(trim({{ acct }}))
      when 'arei_yv_pf_fb'  then 'arei_yv_pf_fb'
      when 'arei_yv_ty_fb'  then 'arei_yv_ty_fb'
      when 'arei_yv_app_fb' then 'arei_yv_app_fb'
      when 'arei_yv_in_fb'  then 'arei_yv_in_fb'
      when 'arei_yv_tcs_fb' then 'arei_yv_tcs_fb'
      when 'arei_yv_odf_fb' then 'arei_yv_odf_fb'
      when 'arei_yv_gen_fb' then 'arei_yv_gen_fb'
      when 'arei_am_app_fb' then 'arei_am_app_fb'
      when 'arei_am_odf_fb' then 'arei_am_odf_fb'
      when 'arei_am_ty_fb'  then 'arei_am_ty_fb'
      when 'arei_am_tcs_fb' then 'arei_am_tcs_fb'
      when 'arei_am_pf_fb'  then 'arei_am_pf_fb'
      when 'arei_am_in_fb'  then 'arei_am_in_fb'
      when 'arei_am_gen_fb' then 'arei_am_gen_fb'
      else null
    end,
    case
      when regexp_contains({{ lp_canon(lp) }}, r'(^|/)(go-)?pf') then 'arei_yv_pf_fb'
      when regexp_contains({{ lp_canon(lp) }}, r'(^|/)(arei-)?typ?') then 'arei_yv_ty_fb'
      when regexp_contains({{ lp_canon(lp) }}, r'(^|/)appp?') then 'arei_yv_app_fb'
      when regexp_contains({{ lp_canon(lp) }}, r'(^|/)in') then 'arei_yv_in_fb'
      when regexp_contains({{ lp_canon(lp) }}, r'(^|/)tcs|tosp') then 'arei_yv_tcs_fb'
      when regexp_contains({{ lp_canon(lp) }}, r'(^|/)odf') then 'arei_yv_odf_fb'
      else 'arei_yv_gen_fb'
    end
  )
{% endmacro %}

{% macro account_id_to_source(account_id_expr) %}
  case trim({{ account_id_expr }})
    when '4022566758069144' then 'arei_yv_in_fb'
    when '5485667568166201' then 'arei_yv_app_fb'
    when '294106705013042'  then 'arei_yv_app_fb'
    when '427327135263004'  then 'arei_yv_gen_fb'
    when '1551395825294055' then 'arei_yv_gen_fb'
    when '1147227329461339' then 'arei_yv_odf_fb'
    when '525411196218006'  then 'arei_yv_ty_fb'
    when '361517792554200'  then 'arei_yv_odf_fb'
    when '3136190503262553' then 'arei_yv_odf_fb'
    when '793814795403709'  then 'arei_yv_odf_fb'
    when '109349775458606'  then 'arei_yv_pf_fb'
    when '5890531374376113' then 'arei_yv_pf_fb'
    when '542329463371555'  then 'arei_yv_tcs_fb'
    when '2593612090906527' then 'arei_yv_tcs_fb'
    when '529982694342141'  then 'arei_yv_tcs_fb'
    when '509062589871148'  then 'arei_yv_ty_fb'
    when 'act_4022566758069144' then 'arei_yv_in_fb'
    when 'act_5485667568166201' then 'arei_yv_app_fb'
    when 'act_294106705013042'  then 'arei_yv_app_fb'
    when 'act_427327135263004'  then 'arei_yv_gen_fb'
    when 'act_1551395825294055' then 'arei_yv_gen_fb'
    when 'act_1147227329461339' then 'arei_yv_odf_fb'
    when 'act_525411196218006'  then 'arei_yv_ty_fb'
    when 'act_361517792554200'  then 'arei_yv_odf_fb'
    when 'act_3136190503262553' then 'arei_yv_odf_fb'
    when 'act_793814795403709'  then 'arei_yv_odf_fb'
    when 'act_109349775458606'  then 'arei_yv_pf_fb'
    when 'act_5890531374376113' then 'arei_yv_pf_fb'
    when 'act_542329463371555'  then 'arei_yv_tcs_fb'
    when 'act_2593612090906527' then 'arei_yv_tcs_fb'
    when 'act_529982694342141'  then 'arei_yv_tcs_fb'
    when 'act_509062589871148'  then 'arei_yv_ty_fb'
    else null
  end
{% endmacro %}
