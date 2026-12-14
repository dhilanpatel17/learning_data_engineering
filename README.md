# Learning Data Engineering

I was taught data engineering through two of Luke Barousse's courses, his Data Engineering course and his dbt for Data Analytics & Engineering course, and this repo holds the projects I built along the way. I'm moving from analyst roles into data engineering. Each project uses the same dataset of real data job postings and takes it a step further than the last: SQL queries first, then a hand-built warehouse, then dbt on DuckDB, then dbt on Databricks.

## What I built

| Project | What I did | Main tools |
| --- | --- | --- |
| [1. Exploratory analysis](01_data_pipeline_fundamental/1_EDA/) | Queried a star schema to find which skills data engineer roles ask for most, which pay best, and which give the best balance of the two | SQL, DuckDB |
| [2. Warehouse and marts](01_data_pipeline_fundamental/2_data_warehousing/) | Loaded raw CSVs from Google Cloud Storage into a star schema warehouse, then built flat, skills, priority and company marts, with one script that rebuilds everything | SQL, DuckDB, GCS |
| [3. dbt pipeline, v1](02_dbt/) | Rebuilt the pipeline in dbt with sources, staging and marts, added tests, and set up GitHub Actions to rebuild it on every push and publish the docs and warehouse | dbt, DuckDB, GitHub Actions |
| [4. dbt pipeline, v2](03_databricks/) | Moved the pipeline to Databricks with medallion layers, a star schema, SCD2 salary history, an incremental fact table and a nightly scheduled job | dbt, Databricks, Unity Catalog |

The [`1.5_batch_processing`](01_data_pipeline_fundamental/1.5_batch_processing/) folder has my lesson exercises on DDL, DML and `MERGE`.

## What I learnt

- Designing a star schema with facts, dimensions and bridge tables, declaring the grain of each table, and keeping mart measures additive so they can be re-aggregated safely.
- Writing idempotent scripts that can be rerun safely, and choosing between full rebuilds, incremental loads and upserts with `MERGE`.
- Using dbt's core features: sources and `ref()`, materialisations, generic, singular and custom tests, Jinja macros, packages, seeds, snapshots and incremental models.
- Keeping every version of a record with SCD2 snapshots, which caught postings whose salaries changed between scrapes.
- Separating dev and prod environments, running CI with GitHub Actions, and scheduling a Databricks job that runs without stored secrets.
- Writing model and column descriptions as I build, and publishing them as a dbt docs site.
- Using data to pick what to learn next: project 1 showed that SQL and Python are the baseline, with Spark, Kafka and one cloud platform as the next most useful skills.

## Live links

- dbt docs for [v1 (DuckDB)](https://dhilanpatel17.github.io/learning_data_engineering/02_dbt/) and [v2 (Databricks)](https://dhilanpatel17.github.io/learning_data_engineering/03_databricks/)
- Each project folder has its own README with the full detail and instructions for running it.
