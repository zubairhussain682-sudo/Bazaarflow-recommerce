# SQL

Each file answers one question. Files written for a journal entry open with a header stating the question, why it matters, how the result is used and the entry it supports. All queries are SELECT-only.

**`schema_understanding/`** — what the tables are and how supply is shaped before anything is measured.

| File | Question |
| --- | --- |
| [`raw_schema.sql`](schema_understanding/raw_schema.sql) | Table definitions, keys and indexes |
| [`units_by_category.sql`](schema_understanding/units_by_category.sql) | How supply distributes across categories, and how many models each spans |
| [`units_by_channel.sql`](schema_understanding/units_by_channel.sql) | How supply distributes across sourcing channels, with each channel's abandonment rate |

**`data_audit/`** — does a field mean what it claims? Checks that have to hold before any seller is read.

| File | Question | Journal |
| --- | --- | --- |
| [`channel_cost_structure.sql`](data_audit/channel_cost_structure.sql) | Is sourcing channel a distinct economic lever, and in what way? | [Channel cost structure](../docs/analysis_journal.md#channel-cost-structure-all-categories-construction-level-check-deliberately-un-scoped) |
| [`buyback_abandonment.sql`](data_audit/buyback_abandonment.sql) | Is buyback's abandonment rate seller behaviour, or something else? | [Buyback abandonment](../docs/analysis_journal.md#data-integrity-check-buyback-abandonment-anomaly) |
| [`exit_state_and_censoring.sql`](data_audit/exit_state_and_censoring.sql) | How do units end, and how many are unresolved at close? | [Cost distributions and exit states](../docs/analysis_journal.md#familiarization-units-cost-distributions-and-exit-state-spread) |
| [`exposure_window.sql`](data_audit/exposure_window.sql) | How much supply arrives late, and how long does an unsold listing stay live? | [The censoring correction](../docs/analysis_journal.md#familiarization-the-censoring-correction--sized-and-bounded) |
| [`positional_inputs.sql`](data_audit/positional_inputs.sql) | Are peer groups populated, does entry price survive repricing, how crowded are groups? | [Positional inputs](../docs/analysis_journal.md#familiarization-positional-inputs--peer-group-population-price-divergence-live-density) |
| [`auction_lot_clustering.sql`](data_audit/auction_lot_clustering.sql) | Do outcomes within an auction lot move together? | [Auction lot structure](../docs/analysis_journal.md#familiarization-auction-lot-structure-and-outcome-clustering) |
| [`revenue_efficiency_inputs.sql`](data_audit/revenue_efficiency_inputs.sql) | How long is capital tied up, what do units sell for, where are losses realised? | [Revenue efficiency inputs](../docs/analysis_journal.md#familiarization-revenue-efficiency-inputs--capital-residence-sale-values-and-the-loss-side) |

**`diagnostics/`** — queries behind scope decisions.

| File | Question | Journal |
| --- | --- | --- |
| [`reputation_and_badge.sql`](diagnostics/reputation_and_badge.sql) | Does seller reputation determine whether listings earn the Select badge? | [Trust leverage scope decision](../docs/analysis_journal.md#scope-decision-trust-leverage-partially-tested-deferred) |
