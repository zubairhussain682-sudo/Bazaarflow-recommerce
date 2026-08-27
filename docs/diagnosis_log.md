# BazaarFlow — Analysis Log

## Familiarization — units table

### Units by category (all categories; structural check)

**Question:** how does supply distribute across the six categories, and what
does that set up for diagnostic resolution?

**Finding:** Supply is two-tier. Smartphones (7,701 units, 27.8%) and laptops
(5,562, 20.1%) lead; lenses, consoles, cameras, and audio cluster tightly at
~13% each. This clustering is structural, not a market signal — supply was
allocated to competitive-neighbourhood fragmentation, not category popularity,
so the four-way tie must not be read as demand.

Model breadth varies sharply and this is bankable: phones span 21 models,
laptops 7, the rest 5–6. Breadth is the number of distinct competitive slots,
not how full each is — density can't be read here (it needs the peer-group
denominator from listings). Consequence for the diagnosis: phones offer the
most cells and the highest diagnostic resolution; the 5-model categories will
run thin, and "insufficient evidence" is the correct, expected output there — a
reason phones is one of the two chosen diagnosis categories.

**Not concluded:** seller counts per category (phones 145 … lenses 83) are
participation — presence in a category, double-counted across categories — not
distinct-seller totals and not intensity. No claim about concentration or
seller value is supported by this table alone; mean units-per-seller would hide
skew and is deliberately not reported.

### Units by source channel (all categories; structural check)

**Question:** is supply spread across sourcing channels or dominated by one —
and does channel access behave as expected?

**Finding:** Five channels, fairly even — buyback 25.1%, retail-return 24.9%,
trade-in 19.8%, auction 17.6%, surplus 12.6%. No channel dominates supply, so
channel is a live variable across the seller base rather than a corner case.

Access: seller participation per channel is near-flat (~330 sellers each for
buyback/retail/trade-in, 261 surplus, 182 auction). Access-gating is
directionally present — auction and surplus are the least-touched — but far
from a hard "large-sellers-only" wall. Channel access is a lean, not a gate.
Caveat banked: this is participation (how many sellers appear in a channel),
not intensity (what share of a seller's volume it carries) — the concentration
question is deferred to a seller-level channel-mix read, where the right
denominator lives.

Flag raised here, resolved below: pre-listing abandonment is concentrated in
direct buyback (~93% of all abandonments), against the initial expectation that
blind channels would abandon most. Logged as a live anomaly at this point;
resolved in the channel-cost-structure entry that follows.

### Channel cost structure (all categories; construction-level check, deliberately un-scoped)

**Question:** before trusting any margin or sourcing-competence reading, does a
seller's sourcing channel behave as a distinct economic lever — and in what way?

**Finding:** Channels separate cleanly on cost level — direct buyback highest
(mean landed ₹21,973), auction lowest (₹9,013), with trade-in, surplus, and
retail-return between. This confirms the squeeze is real: two sellers listing
the same model can carry materially different cost floors depending on how they
sourced, so margin is a genuine axis of seller value, not a restatement of
price.

But channels do not separate on cost predictability. The acquisition-to-refurb
relationship is uniformly moderate-positive across all five channels
(0.42–0.52), and landed-cost spread does not follow the expected pattern —
buyback, which should be the most predictable, carries the widest spread
(₹19,743). So the intuition that "blind channels carry unpredictable cost while
inspected channels are reliable" does not hold in this marketplace: channel
tells you how expensive, not how risky.

Resolves the abandonment anomaly: buyback's pre-listing abandonment
concentration is the downstream symptom of its wide landed-cost spread — a
wider distribution has a fatter tail past the point where refurb exceeds viable
resale, so the abandonment rule fires there hardest. One cause, two visible
effects; not a separate irregularity.

**Licenses / costs:**

- Keeps: channel-cost level as an input to the buys-well reading (did a seller
  source cheaply and cleanly). Margin and revenue-efficiency foundations intact.
- Removes: channel as a risk-profile instrument. Sourcing sophistication cannot
  be read from cost-variance management by channel, because that variance
  signature isn't present. The buys-well diagnosis rests on cost level and
  outcomes, not risk management.

**Where it points:** channel is a real but single-dimensional lever (level, not
risk). Sourcing-competence claims must be scoped to "sourced cheap/clean" and
must not overreach into "managed blind-channel risk well." Next familiarization
step returns to the two diagnosis categories (phones, consoles) and the
cost/price columns the value axes consume.

**Discipline note:** this check ran across all six categories deliberately — it
characterizes marketplace-wide cost structure, which is category-independent;
narrowing to two categories would weaken the read for no gain. Scope narrows
for diagnosis; it stays wide for structural checks.

## Data-integrity check: buyback abandonment anomaly

**Question:** Direct-buyback shows a 14.5% pre-listing abandonment rate —
roughly 20× every other sourcing channel. Before trusting abandonment as a
sourcing-quality signal, is this real seller behaviour or a data artifact?

**Method:** Two cuts on the units table. (1) Cost signature by channel × fate.
The other four channels abandon coherently — units where refurb cost exceeds
what the unit can recover (refurb-to-acquisition ratio > 1). Buyback inverts:
its abandoned units carry higher acquisition cost and lower, in-line refurb
(ratio ~0.11). (2) Buyback broken out by category × fate against an all-category
cost baseline, to test whether the pattern is genuine or just category mix
(abandoned units skewing toward expensive categories).

**Result:** The acquisition-cost gap holds within all six categories — abandoned
buyback units run ~2× the acquisition cost of listed ones, consistently, with
no thin-cell noise. So it's a real within-category pattern, not a composition
effect. But refurb-to-acquisition stays uniformly low (~0.08–0.13) and nearly
identical between abandoned and listed units — these are not units killed by
expensive repairs.

**Reading:** This doesn't hold together as seller behaviour. No operator
harvests a cheaply-repairable unit for parts because it was expensive to buy —
they'd list it to recover the outlay. And the effect is implausibly uniform: a
clean ~2× multiple across all six categories, where real sourcing behaviour
would vary by category and operator. A pattern that regular is a signature of
the upstream data pipeline, not the market — buyback's abandonment flag appears
tied to acquisition cost rather than repair economics.

**Impact on the analysis:** Buyback abandonment can't be used as a "buys badly"
/ sourcing-competence signal — it tracks acquisition price, not sourcing skill.
Any metric leaning on it (liquidity contribution, the buys-well/sells-well
sourcing read) must exclude or flag buyback. The anomaly is contained to
buyback — the other four channels' abandonment data is coherent and usable.

**Open:** Confirm against the upstream data-capture logic before finalizing;
behaviour-level evidence is strong but the root cause should be verified at
source.

## Familiarization: units cost distributions and exit-state spread

**Question:** Do the continuous cost columns (acquisition, refurb, recovery)
match the structure the model intends, and how much of supply is unresolved at
the observation window's close — the censoring the liquidity metric will have to
correct for?

**Method:** Rendered the three cost columns' shape via the Python harness (SQL
pull → ECDF/histogram by skew), each pulled in its own scope so per-column NULL
meaning is preserved — recovery_value filtered to `IS NOT NULL` so its shape
describes actual recoveries, not a blend of not-applicable and genuine-zero.
Exit-state spread and the censored count read in SQL (a table, not a picture).

![acquisition_cost distribution](../analysis/plots/acquisition_cost.png)

![refurb_cost distribution](../analysis/plots/refurb_cost.png)

![recovery_value distribution, recovery-bearing exits](../analysis/plots/recovery_value_resolved_recovery_bearing.png)

**Result:** acquisition_cost right-skewed (median ₹8,591, p90 ₹28,231, p99
₹66,520, skew 2.7). refurb_cost sharply heavy-tailed (median ₹905, p99 ₹19,320,
skew 6.4). recovery_value on recovery-bearing exits (n=4,721) right-skewed
(median ₹1,993, skew 3.0). No NULLs in acquisition or refurb. Exit-state: sold
60.5%, unresolved/censored 22.5% (6,232), wholesale_liquidation 4.0%,
abandoned_pre_listing 3.9%, parts_harvest 3.5%, write_off 2.8%, recycle 2.8%.

**Reading:** Cost columns behave as the model intends — the refurb heavy tail
(mostly-small, rare-catastrophic) is the real mechanism, not an artifact. This
is load-bearing downstream: refurb feeds the write-off term in revenue
efficiency, so the catastrophic tail is a genuine margin-destruction path. The
dominant read is the 22.5% censored: units acquired but unresolved when the
window closed at week 52.

**Impact on analysis:** 22.5% censored is the denominator-honesty fact for
liquidity contribution — counting these as sell-through failures would punish
sellers whose newest inventory hasn't had time to resolve, and that bias falls
hardest on scaling sellers (largest, newest cohort). Liquidity must gate on
fully-exposed cohorts, not raw acquired-vs-sold. Bank 22.5% as the size of the
correction.

**Open:** Population-level familiarization only — no per-category or per-seller
cut, nothing about seller value read here. Recovery shape covers only
recovery-bearing exits; write-off zeros and not-applicable NULLs are separate
facts on the exit-state table, not this distribution.

## Familiarization: the censoring correction — sized and bounded

**Question:** 22.5% of units were unresolved when the observation window closed
at week 52. Liquidity contribution is a completion rate (units sold ÷ units
acquired), so unresolved units cannot sit in its denominator as failures. Two
things needed pinning before that correction is implementable: how much supply
sits inside the danger zone, and where exactly the exposure boundary falls.

**Method:** Two cuts. (1) Acquisition timing across the 52-week window, bucketed
to weeks with a running cumulative share, to see the growth curve's shape and
size the supply acquired late. (2) Empirical exposure window, measured as
live-duration (`deactivated_at − created_at`) on listings that died unsold —
joined to units and filtered on `exit_type <> 'sold'` so sale-deaths (fast, good
outcomes) don't contaminate the measurement of staleness-deaths.

**Result:** Acquisition is monotonically back-loaded — 52 units in week 0
climbing to 1,083 in week 51; weeks 44–51 alone carry ~30% of all supply.
Cumulative share at week 39 is 56.8%, so 43.2% of supply was acquired inside the
final 13 weeks. The exposure window is not approximate: of 3,635 stale-death
listings, 80.1% died at exactly 13 live-weeks and 19.9% at 14 (weekly-tick
rounding of a fixed threshold). Nothing dies earlier or later — listing
deactivation is a hard 13-week rule.

**Reading:** The 13-week exposure window is confirmed empirically, not borrowed
from spec — so the fully-exposed cutoff at week 39 (52 − 13) is exact. Because
acquisition accelerates through the window, the gate does not trim a thin tail;
it excludes the fattest part of the distribution. That 43.2% is a direct
consequence of marketplace growth, not a data problem.

**Impact on analysis:** Liquidity contribution computes only over units acquired
on or before week 39 — roughly 15,700 fully-exposed units. Critically, this gate
attaches to the metric, not to the dataset: units acquired after week 39 remain
fully admissible for revenue efficiency (which needs a resolved outcome, not a
full window), for all cost and sourcing reads, and for peer-group density.
Applying the exposure filter globally would discard real information from
questions that never needed it. The residual constraint is not supply loss but
cell-level power at seller × category grain — small or late-joining sellers may
hold zero fully-exposed units, which returns "insufficient exposure," a valid
output structurally distinct from deprioritize. Phones and consoles, the
in-scope categories, are the two best able to absorb the gate (densest cells,
over-provisioned respectively).

**Open:** Exposure-gated cohort sizes at seller × category grain are a
diagnosis-phase question, not read here. The exit-type mix among stale-deaths
(how dead stock is disposed of — liquidation vs parts vs write-off vs recycle)
is a separate thread feeding revenue efficiency's recovery term; not pursued in
this pass.
