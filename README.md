# DBT Landing-page Attribution vs Spend and Purchase Date

Simplified **Kimball-style** marketing data warehouse on **BigQuery**, orchestrated with **dbt**. Built for agency use (e.g. [Wpromote](https://www.wpromote.com/)): one pipeline, configurable per client, with sources, tests, docs, snapshots, and marts.

## What’s included

- **Sources** — Raw tables (AnyTrack, ad_insights) with freshness and optional source tests
- **Staging** — `stg_ad_insights`, `stg_purchases`, `stg_pageviews` (views)
- **Dimensions** — `dim_date`, `dim_source`, `dim_landing_page`, `dim_campaign` (conformed)
- **Facts** — `fact_orders_daily`, `fact_fb_spend_daily`, `fact_pageviews_daily` (partitioned/clustered)
- **Marts** — `mart_orders`, `mart_fb_spend`, `mart_combined` (BI-ready)
- **Tests** — Uniqueness, not_null, relationships (FK), optional custom tests
- **Docs** — `dbt docs generate` for lineage and descriptions
- **Snapshots** — `snap_campaigns` (SCD Type 2 on ad insights)
- **Seeds** — `source_channel_mapping.csv` for channel/pattern mapping
- **Macros** — Surrogate keys and source mapping (replace BQ UDFs; override per client)

## Quick start

```bash
git clone https://github.com/<your-gh-user>/dbt-landingpage-attrib-vs-spend-purchase.git
cd dbt-landingpage-attrib-vs-spend-purchase
pip install -r requirements.txt   # or use a venv
```

Set project/dataset (env or `profiles.yml` / `profiles.yml.example`):

```bash
export DBT_BQ_PROJECT=your-gcp-project
export DBT_BQ_DATASET=marketing_dwh
```

Configure vars in `dbt_project.yml` or CLI:

- `bq_project`, `raw_dataset`, `silver_dataset`, `gold_dataset` — where raw/silver/gold live
- `min_date` — optional filter to reduce scan (e.g. `2023-01-01`)

```bash
dbt deps
dbt seed
dbt run
dbt test
dbt docs generate
dbt docs serve
```

## dbt features used (Wpromote-style)

| Feature | Use |
|--------|-----|
| **Sources** | Raw BigQuery datasets; freshness (warn/error after N hours); source-level tests |
| **Staging** | Light clean and key generation; refs from sources only |
| **Refs** | Lineage and correct run order (staging → facts/dims → marts) |
| **Tests** | unique, not_null, relationships (FK), accepted_values where useful |
| **Docs** | Schema YAML + `dbt docs generate` for lineage and BI handoff |
| **Snapshots** | SCD Type 2 on ad insights for historical spend/performance |
| **Seeds** | Channel/source mapping (e.g. `source_channel_mapping.csv`) |
| **Macros** | Surrogate keys, source mapping, extract_campaign_id (client-overridable) |
| **Vars** | Per-client project/datasets and `min_date` without code change |
| **Partition/cluster** | Facts partitioned by `date_key`, clustered by keys |

## Layout

```
models/
  sources.yml          # Raw sources + freshness
  staging/             # stg_ad_insights, stg_purchases, stg_pageviews
  intermediate/       # dim_* and fact_*
  marts/              # mart_orders, mart_fb_spend, mart_combined
macros/                # surrogate_keys, source_map (replace UDFs)
seeds/                 # source_channel_mapping.csv
snapshots/             # snap_campaigns (ad insights SCD2)
tests/                 # (optional) custom data tests
```

## Requirements

- BigQuery (GCP project + dataset)
- Python 3.8+
- `dbt-bigquery` (e.g. `pip install dbt-bigquery`)
- Raw tables: `anytrack_purchase`, `anytrack_advpageview`, `ad_insights` in the configured raw dataset (or point sources to client-specific datasets)

## Docs and ADRs

- Design decisions: `/docs/adr/` (add as you go).
- Run `dbt docs generate && dbt docs serve` and open the URL for lineage and schema.

## License

Use and adapt as needed; retain attribution if required by upstream repo.
