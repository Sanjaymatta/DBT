# dbt_learn

A layered `dbt` project for Databricks that models source data through `bronze`, `silver`, and `gold` layers, adds testing and audit logic, and demonstrates snapshot-based history tracking for slowly changing entities.

## Overview

This project is structured like a small real-world analytics engineering repo:

- `bronze` loads raw source objects into analytics-ready base tables
- `silver` standardizes and validates data for downstream use
- `gold` builds reporting marts and business-facing aggregates
- `snapshots` track historical changes for entities that need SCD-style history
- `seeds` provide lightweight reference data for reporting logic
- `macros` hold reusable project utilities and custom tests

The warehouse target is Databricks, and the project is configured to support multiple environments using `target.catalog`.

## Architecture

### Source Layer

Defined in `models/source/sources.yml`.

Current source tables:

- `fact_sales`
- `fact_returns`
- `dim_date`
- `dim_store`
- `dim_product`
- `dim_customer`
- `items`

The source database is resolved dynamically using:

```yml
database: '{{target.catalog}}'
```

That means the same project can point to different Databricks catalogs depending on the selected target.

### Bronze Layer

The bronze layer lives in `models/bronze/` and is materialized as tables in the `bronze` schema.

Current bronze models:

- `bronze_sales`
- `bronze_returns`
- `bronze_customer`
- `bronze_product`
- `bronze_store`
- `bronze_date`

Purpose of bronze:

- land raw source objects into managed dbt relations
- preserve source structure with minimal transformation
- create a stable base for downstream modeling

### Silver Layer

The silver layer lives in `models/silver/` and is materialized primarily as views in the `silver` schema.

Current silver models:

- `silver_sales`
- `silver_returns`
- `silver_customer`
- `silver_product`
- `silver_store`
- `silver_date`
- `audit/silver_sales_audit`

Purpose of silver:

- standardize raw bronze relations
- apply quality filters and light business logic
- add audit metadata for lineage and observability
- prepare clean reusable datasets for marts

`silver_sales` is the most business-aware silver model right now. It:

- removes rows with null `sales_id`
- filters negative `gross_amount` and `net_amount`
- derives `gross_amount_clean`
- derives `net_amount_clean`
- derives `discount_rate`
- classifies each row into `pricing_status`

The project also uses a reusable macro in `macros/silver_audit_columns.sql` to stamp rows with:

- `transformed_at`
- `record_source`
- `dbt_target_name`

### Gold Layer

The gold layer lives in `models/gold/` and is materialized as tables in the `gold` schema.

Current gold models:

- `gold_sales_kpis`
- `gold_pricing_performance`
- `gold_discount_band_summary`
- `source_gold_items`
- `audit/gold_sales_quality_scorecard`

Purpose of gold:

- produce reporting-ready, business-facing models
- expose KPIs and summary marts for dashboards
- centralize business definitions used by analysts and BI tools

Gold model summary:

- `gold_sales_kpis`: top-level sales KPIs such as total sales count, gross sales, net sales, discount totals, and pricing mix
- `gold_pricing_performance`: pricing performance by `pricing_status`, enriched with seeded reporting labels
- `gold_discount_band_summary`: discount analysis grouped into discount bands
- `gold_sales_quality_scorecard`: audit model showing filtering impact and rejection rate from bronze to silver
- `source_gold_items`: latest-state gold-prep model for item entities used as the input to snapshots

## Snapshots

Snapshots live in `snapshots/`.

Current snapshot:

- `gold_items`

This snapshot uses:

- `strategy='timestamp'`
- `unique_key='item_id'`
- `updated_at='item_updated_at'`

Why it exists:

- to preserve item history over time
- to support SCD-style tracking for changes in item attributes
- to give downstream users both current-state and historical-state options

## Seeds

Seeds live in `seeds/` and are loaded into the `reference` schema.

Current seed:

- `pricing_status_lookup.csv`

This seed standardizes:

- pricing status labels
- display names
- sort order
- business meaning

It is used by the gold pricing mart to provide consistent reporting semantics.

## Macros

Custom macros live in `macros/`.

Current project macros:

- `generate_schema.sql`: custom schema naming behavior
- `silver_audit_columns.sql`: shared audit metadata columns for silver models
- `test_non_negative.sql`: reusable generic test for numeric non-negative validation

## Tests

Tests are defined through model and seed YAML files and custom macros.

Examples of validations in this project:

- `not_null`
- `unique`
- `accepted_values`
- custom `non_negative`

Current tested areas include:

- `sales_id` uniqueness and null checks
- non-negative pricing fields in silver
- accepted values for `pricing_status`
- key and display-order checks for seeded reference data

## Materialization Strategy

The project currently follows this pattern:

- `bronze` -> `table`
- `silver` -> `view`
- `silver/audit` -> `table`
- `gold` -> `table`
- `gold/audit` -> `table`
- `seeds` -> `reference` schema
- `snapshots` -> `snapshot` schema

This is a common pattern for balancing:

- reliability in base layers
- agility in transformation layers
- performance for reporting outputs

## Project Structure

```text
dbt_learn/
|-- analyses/
|-- logs/
|-- macros/
|-- models/
|   |-- bronze/
|   |-- silver/
|   |   `-- audit/
|   |-- gold/
|   |   `-- audit/
|   |-- source/
|   `-- example/
|-- seeds/
|-- snapshots/
|-- tests/
|-- dbt_project.yml
|-- profiles.yml
`-- README.md
```

## Environment Targets

The project profile currently defines:

- `dev`
- `test`

Both are Databricks targets, and the selected target controls the catalog used by `sources.yml`.

Recommended practice before sharing or deploying:

- remove any hardcoded access tokens from `profiles.yml`
- switch secrets to environment variables
- keep `profiles.yml` local and exclude secrets from version control

A safer pattern looks like:

```yml
token: "{{ env_var('DBT_DATABRICKS_TOKEN') }}"
```

## Local Setup

### 1. Clone the repository

```bash
git clone <your-repository-url>
cd DBT/dbt_learn
```

### 2. Create a Python virtual environment

```bash
python -m venv .venv
```

Activate it:

```bash
.venv\Scripts\activate
```

### 3. Install dbt for Databricks

```bash
pip install dbt-databricks
```

If you want tighter reproducibility, pin the version used by your team, for example a `1.10.x` compatible release.

### 4. Configure your profile

You can either:

- use the included `profiles.yml` as a local-only file
- or move credentials to environment variables and keep a sanitized profile

Minimum settings required:

- Databricks host
- SQL warehouse HTTP path
- catalog
- schema
- token
- target name

### 5. Validate the connection

```bash
dbt debug --profiles-dir .
```

## Running the Project

From the `dbt_learn` directory:

Run only bronze:

```bash
dbt run --select bronze --profiles-dir .
```

Run silver:

```bash
dbt run --select silver --profiles-dir .
```

Run gold:

```bash
dbt run --select gold --profiles-dir .
```

Load seeds:

```bash
dbt seed --profiles-dir .
```

Run snapshots:

```bash
dbt snapshot --profiles-dir .
```

Run tests:

```bash
dbt test --profiles-dir .
```

Build the whole project:

```bash
dbt build --profiles-dir .
```

Build for a specific target:

```bash
dbt build --target dev --profiles-dir .
dbt build --target test --profiles-dir .
```

## Suggested Execution Order

For a fresh local setup:

1. `dbt debug --profiles-dir .`
2. `dbt seed --profiles-dir .`
3. `dbt run --select bronze --profiles-dir .`
4. `dbt run --select silver --profiles-dir .`
5. `dbt run --select gold --profiles-dir .`
6. `dbt snapshot --profiles-dir .`
7. `dbt test --profiles-dir .`

Or simply:

```bash
dbt build --profiles-dir .
dbt snapshot --profiles-dir .
```

## Documentation

Generate dbt docs:

```bash
dbt docs generate --profiles-dir .
dbt docs serve --profiles-dir .
```

This will help you inspect:

- lineage between bronze, silver, and gold models
- test coverage
- column descriptions
- source-to-model dependencies

## Intended Audience

This project is a good fit for:

- people learning modern analytics engineering patterns
- dbt beginners who want a layered project example
- teams building a Databricks + dbt starter repository
- portfolio and showcase use cases

## What This Project Demonstrates

- layered medallion-style modeling
- reusable macros
- generic and custom data tests
- reference data via seeds
- audit models for observability
- business marts for reporting
- SCD-style history with snapshots
- environment-aware source configuration

## Notes For Contributors

If you want to extend this project further, strong next steps would be:

- add richer joins between sales and dimension tables in silver or gold
- add more business marts for store, product, or customer analysis
- introduce exposures and metrics
- parameterize secrets fully through environment variables
- add CI checks for `dbt build` and `dbt snapshot`
- add more column-level documentation and contracts

## Quick Start For Reviewers

If you are opening this project for the first time and just want to understand it fast:

1. Start with `models/source/sources.yml`
2. Review `models/bronze/` for raw ingestion
3. Review `models/silver/silver_sales.sql`
4. Review `models/gold/gold_sales_kpis.sql`
5. Review `snapshots/gold_items.sql`
6. Run `dbt docs generate --profiles-dir .`

## License / Usage

Use this repository as a learning project, starter template, or portfolio example. Before publishing publicly, make sure all credentials, tokens, and any environment-specific secrets are removed or externalized.
