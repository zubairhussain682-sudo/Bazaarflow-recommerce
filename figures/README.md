# Figures

Each figure is shown beside the question it answered in the [analysis journal](../docs/analysis_journal.md). Every one is drawn from SQL by a script in [`scripts/figures/`](../scripts/figures); the query is part of the script, so the aggregation behind each chart stays readable.

| # | Figure | What it shows | Discussed in | Drawn by |
| --- | --- | --- | --- | --- |
| 01 | [Acquisition cost distribution](figure_01_acquisition_cost_distribution.png) | Right-skewed acquisition cost across all units, with no missing values. | [Cost distributions and exit states](../docs/analysis_journal.md#familiarization-units-cost-distributions-and-exit-state-spread) | [`units_cost_shapes.py`](../scripts/figures/units_cost_shapes.py) |
| 02 | [Refurb cost distribution](figure_02_refurb_cost_distribution.png) | A sharply heavy tail: mostly small repairs, rarely catastrophic ones. | [Cost distributions and exit states](../docs/analysis_journal.md#familiarization-units-cost-distributions-and-exit-state-spread) | [`units_cost_shapes.py`](../scripts/figures/units_cost_shapes.py) |
| 03 | [Recovery value distribution](figure_03_recovery_value_distribution.png) | Recovery on exits that return something. Units with no applicable recovery are excluded rather than read as zero. | [Cost distributions and exit states](../docs/analysis_journal.md#familiarization-units-cost-distributions-and-exit-state-spread) | [`units_cost_shapes.py`](../scripts/figures/units_cost_shapes.py) |
| 04 | [Capital burden by fate](figure_04_capital_weeks_by_fate.png) | Dead stock costs no more to buy than stock that sells, but ties up about three times the capital-time. | [Revenue efficiency inputs](../docs/analysis_journal.md#familiarization-revenue-efficiency-inputs--capital-residence-sale-values-and-the-loss-side) | [`revenue_efficiency_plots.py`](../scripts/figures/revenue_efficiency_plots.py) |
| 05 | [Recovery by disposal route](figure_05_recovery_by_exit_route.png) | Each disposal route returns a distinct share of landed cost, with ranges that do not overlap. | [Revenue efficiency inputs](../docs/analysis_journal.md#familiarization-revenue-efficiency-inputs--capital-residence-sale-values-and-the-loss-side) | [`revenue_efficiency_plots.py`](../scripts/figures/revenue_efficiency_plots.py) |

To redraw them, run the two scripts from the repository root with the database loaded. Both write here under these names.
