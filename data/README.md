# Data in this repository

This repository is an analytical record, not a data store.

The eight full-resolution tables — sellers, buyers, models, units, listings, interactions, orders and price history, around 1.8 million funnel events in all — are maintained in the analysis environment, outside Git. They are large, and a version-control history is the wrong place to keep them.

What the repository holds instead is what someone needs to understand and check the reasoning:

- **Samples** — the first 200 rows of each table in [`samples/`](samples), with every column the full table carries, to show grain and structure. `models` has 49 rows in total, so its sample is the whole table.
- **Methodology and reasoning** — the analysis journal in [`docs/`](../docs).
- **SQL** — the queries behind each logged decision in [`sql/`](../sql), with the table definitions in [`raw_schema.sql`](../sql/schema_understanding/raw_schema.sql).
- **Analytical code** — the distribution harness in [`src/`](../src) and the scripts that draw the published figures in [`scripts/figures/`](../scripts/figures).
- **Visual outputs** — in [`figures/`](../figures).

Blank fields carry meaning. In `units`, an empty `exit_type` means the unit had not resolved when observation closed, and an empty `recovery_value` means no recovery applies — which is not the same fact as a recovery of zero. The load scripts in [`scripts/setup/`](../scripts/setup) preserve that distinction as `NULL` and check it after loading.
