# Automated Job Postings Pipeline (v1): dbt + DuckDB

[![dbt build & publish](https://github.com/dhilanpatel17/SQL_Data_Engineering_Projects/actions/workflows/dbt_build.yml/badge.svg)](https://github.com/dhilanpatel17/SQL_Data_Engineering_Projects/actions/workflows/dbt_build.yml)
[![dbt Docs](https://img.shields.io/badge/dbt_docs-live-blue)](https://dhilanpatel17.github.io/SQL_Data_Engineering_Projects/)

![dbt pipeline diagram](img/pipeline.png)

A public dbt + DuckDB pipeline over about 692k real job postings. GitHub Actions rebuilds the warehouse and republishes it on every push.

- Models the raw postings into tested, documented insight marts
- Publishes the docs site and the finished warehouse, open to anyone with no credentials
- Runs on GitHub Actions on every push to `main` and every Monday

> This is v1 of the pipeline, built with free, local-friendly tools: DuckDB as the warehouse and GitHub Actions as the scheduler. v2 is production-ready using databricks.

| What I built | How I implemented it | Where to look |
| --- | --- | --- |
| dbt pipeline | sources → cleaned model → insight marts | [`analytics/models/`](analytics/models/) |
| Data tests | `not_null` on `job_postings.job_title`; `unique` / `not_null` on the `monthly_summary` grain | [`schema.yml`](analytics/models/schema.yml) |
| Hosted dbt docs | lineage, descriptions, column tests | [Live docs site](https://dhilanpatel17.github.io/SQL_Data_Engineering_Projects/) |
| Public CI | build, test and publish on every push | [Actions workflow](https://github.com/dhilanpatel17/SQL_Data_Engineering_Projects/actions/workflows/dbt_build.yml) |
| Environments | local `dev` vs CI `prod` targets | [`ci/profiles.yml`](ci/profiles.yml) |
| Published warehouse | one `ATTACH`, queryable by anyone | [Query it](#query-the-published-warehouse) |

## The dbt pipeline

Raw postings flow through three dbt layers: declared sources, a cleaned staging view, then insight marts. Tests run as part of every build. This is the full DAG:

![dbt dag diagram](img/DAG.png)

The dbt features doing the work:

| dbt feature | How I used it |
| --- | --- |
| Declared sources (no hardcoded paths in SQL) | [`sources.yml`](analytics/models/sources.yml) + `source('raw', 'job_postings')` |
| Model dependencies | `ref()` everywhere downstream; dbt resolves order and parallelism |
| Materialisations | project default `table`; [`job_postings`](analytics/models/job_postings.sql) overridden to `view` |
| Data tests | `not_null` on `job_title`; `unique` / `not_null` on `monthly_summary.month` in [`schema.yml`](analytics/models/schema.yml) |
| Environments | local `dev` vs CI `prod` targets ([`ci/profiles.yml`](ci/profiles.yml)) |

`dbt build` compiles the SQL, materialises the models and fails the run if any test fails. The same command runs locally and in CI.

## Production

GitHub Actions runs the whole pipeline: [`.github/workflows/dbt_build.yml`](../.github/workflows/dbt_build.yml) (at the repo root, since this project lives in the `02_dbt/` subfolder).

| Trigger | What happens |
| --- | --- |
| Push to `main` touching `02_dbt/` or the workflow | Full rebuild |
| Weekly (Monday, 06:17 UTC) | Scheduled rebuild |
| Manual (`workflow_dispatch`) | Run button in the Actions UI |

On each run, Actions:

1. Installs dependencies with `uv`
2. Downloads the raw parquet files
3. Runs `dbt build` with the committed CI profile (`prod`)
4. Publishes `prod.duckdb` as an asset on the `warehouse` GitHub Release

The badge at the top of this README links to the latest runs.

## Query the published warehouse

You don't need to clone anything. [Install DuckDB](https://duckdb.org/docs/installation/) (`brew install duckdb`), then from a `duckdb` session:

```sql
INSTALL httpfs;
LOAD httpfs;

ATTACH 'https://github.com/dhilanpatel17/SQL_Data_Engineering_Projects/releases/download/warehouse/prod.duckdb' AS jobs;
USE jobs;
SHOW TABLES;

SELECT * FROM top_locations;
SELECT * FROM monthly_summary;
```

## Docs

The docs site is generated with `dbt docs generate` and served by GitHub Pages from the `docs/` folder at the repo root:

**[dhilanpatel17.github.io/SQL_Data_Engineering_Projects](https://dhilanpatel17.github.io/SQL_Data_Engineering_Projects/)**

The site shows the full lineage graph (sources → models → marts), the model and column descriptions from the YAML, and which columns carry tests.

## Run it yourself

```bash
git clone https://github.com/dhilanpatel17/SQL_Data_Engineering_Projects.git
cd SQL_Data_Engineering_Projects/02_dbt
uv sync
uv run python scripts/download_data.py
cd analytics && uv run dbt build --profiles-dir ../ci
```

`--profiles-dir ../ci` uses the committed `prod` profile, which writes to `data/prod.duckdb`. If you have your own `~/.dbt/profiles.yml` with an `analytics` profile, drop the flag to build your `dev` target instead.

To view the docs locally (from `02_dbt/analytics`):

```bash
uv run dbt docs generate --profiles-dir ../ci
uv run dbt docs serve --profiles-dir ../ci
```

## Project layout

```text
SQL_Data_Engineering_Projects/
├── .github/workflows/dbt_build.yml   # CI: build, test, publish
├── docs/                             # dbt docs site (GitHub Pages)
└── 02_dbt/
    ├── ci/profiles.yml               # prod DuckDB target for Actions
    ├── data/                         # raw + warehouses (gitignored; CI regenerates)
    ├── analytics/
    │   ├── dbt_project.yml
    │   └── models/                   # sources, staging, marts, schema.yml
    └── scripts/download_data.py      # fetch raw parquet before build
```

*Built as Project 1 of Luke Barousse's [dbt for Data Analytics & Engineering course](https://www.lukebarousse.com) (lessons 1.01–2.02). The dataset is real job postings scraped daily, downloaded from the course's `dataset-v1` release.*
