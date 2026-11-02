# BazaarFlow — Seller-Value Intelligence for a Re-Commerce Marketplace

## 1. The problem

A used-and-refurbished electronics marketplace — multi-seller, ~350 sellers,
six categories from smartphones to camera lenses — has reached the stage every
marketplace hits. Platform resources are finite and do not scale with seller
count: account-manager time, promotional slots, working-capital advances,
certification fast-tracks, placement. Meanwhile the seller base has stratified.
Some sellers carry whole categories. Some are quietly declining. Some are
solid operators standing in the wrong place. A long tail is marginal.

Today those calls are made ad hoc by category teams — allocation by anecdote.
The platform suspects what most platforms at this stage suspect: it is
over-supporting vocal, mediocre sellers and neglecting quiet, strong ones.

## 2. The engagement

Build a defensible, evidenced basis for deciding where seller support goes:
who to grow, who to retain, who to redirect, who to stop spending on.

Not a leaderboard — a diagnosis. A ranking answers *who*; the platform's
decisions need *why*. The same seller might need a certification unlock, a
repositioning nudge, or nothing at all, and a score cannot distinguish those.

The working grain is **seller × category**. The same seller can merit opposite
actions in different categories, so every verdict is issued at the cell level,
not the account level.

## 3. The four actions

Every seller-category cell resolves to one of four action families. Each
verdict carries a named trigger, because the trigger determines the
prescription.

**Enable** — unrealized capability with a removable constraint. The constraint
is named: a certification gate, thin exposure, demand-position, a sourcing
limitation, or listing quality. Five different constraints, five different
prescriptions — "good seller, give them more" is a compliment, not a plan.

**Protect** — realized value under threat. The threat splits: to the seller
(margin collapse, sustained decline — they may leave) or to the platform
(dependency — a seller carrying a large share of a category's liquidity with
no bench behind them, which can warrant protection even when the seller is
doing fine).

**Nudge** — misallocation. The seller is fine; where they stand isn't.
Resolves to pricing, positioning, or sourcing.

**Deprioritize** — the residual, reached only after enable, protect, and nudge
have each been ruled out. It carries the highest evidence bar of the four,
despite feeling like it needs the least, because its error is invisible: a
wrongly starved seller generates no counterfactual data, so the mistake is
never detected.

## 4. Method and discipline

Verdicts are read off a diagnostic panel built from raw seller behaviour:

- **Seven value axes** — liquidity contribution, revenue efficiency, premium
  capability, trust leverage, stability, category-architecture contribution,
  funnel efficiency. Each measures something a seller *creates*.
- **Three risk modifiers** — dependency, overreach, commodity-trap. Each
  measures an exposure that a value axis *generates*; none can be high where
  its parent axis is absent.

Three disciplines hold throughout:

1. **Traceability.** Every verdict traces to raw behaviour — timestamped
   events, unit costs, price positions — never to an opaque composite score.
2. **Censoring is answered, not hidden.** Sellers too new to judge, or whose
   newest inventory hasn't had time to resolve, receive an explicit
   *insufficient evidence* — a first-class result, not a forced verdict.
3. **Falsifiability.** Each prescription ships with its falsification
   condition: the observation that would prove it wrong. The analysis stops at
   prescription — it does not model post-intervention outcomes.

## 5. How to read this repository

1. **[The business problem](docs/business_problem.md)** — the decision this analysis supports, and where its evidence stops.
2. **[The analytical framework](docs/analytical_framework.md)** — the four actions, the diagnostic panel, and why the evidence bar runs backwards.
3. **[The analysis journal](docs/analysis_journal.md)** — the reasoning in the order it happened, with each figure shown beside the question it answered.
4. **[Measurement methodology](docs/measurement_methodology.md)** and **[the data model](docs/data_model.md)** — the rules and the tables, when you want the definition behind a number.
5. **[SQL](sql/README.md)**, **[figures](figures/README.md)** and **[data](data/README.md)** — the queries, the charts and what is stored here.

```text
README.md                     this overview
docs/
  business_problem.md         the decision this analysis supports
  analytical_framework.md     decision → cell → panel → verdict
  data_model.md               the eight tables, their grains and what blank means
  measurement_methodology.md  every rule, the mistake it prevents, and its evidence
  analysis_journal.md         how the reasoning developed, figure by figure
figures/
  README.md                   index: what each figure shows and where it is discussed
  figure_*.png                the figures themselves
sql/
  schema_understanding/       table definitions and the shape of supply
  data_audit/                 does a field mean what it claims — checks before any seller is read
  diagnostics/                queries behind scope decisions
src/
  harness.py                  SQL pull → distribution shape, with explicit NULL reporting
scripts/
  figures/                    the scripts that draw the published figures
  setup/                      database load and post-load verification
data/
  README.md                   what is and is not stored here
  samples/                    200 rows of each of the eight tables
```

**Setup:** with the full tables available locally, `python scripts/setup/load_and_verify.py --database bazaarflow_ii` creates the database, loads all eight tables, and verifies row counts and NULL integrity against source. The full tables are kept outside Git — see [data](data/README.md).

---

*Analysis in progress: the diagnostic panel and the seller × category action
map build on this repository as the data layer.*
