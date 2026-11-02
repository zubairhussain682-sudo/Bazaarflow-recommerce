# Measurement methodology

Every seller verdict in this analysis rests on a handful of measurements, and each one has a way of going wrong that looks perfectly reasonable on the page. This document sets out each rule, the mistake it exists to prevent, and the evidence that shaped it. The reasoning behind each rule — the order it happened in, and what it cost us to get wrong first — is in the [analysis journal](analysis_journal.md).

## Landed cost: what a unit really cost

**Rule:** a unit's landed cost is its `acquisition_cost` plus its `refurb_cost` — what the seller paid for it and what it took to make it sellable. Margin is sale value minus landed cost. It is always **derived in analysis and never stored**, so the parts that produce it stay visible on their own.

**Why it matters:** a seller can be good at buying and poor at selling, or the reverse, and the action differs completely ([framework](analytical_framework.md#how-the-panel-turns-into-a-verdict)). Fold cost and price into one stored margin and those two sellers become the same number.

**What the evidence showed:** acquisition cost is right-skewed — median ₹8,591, p99 ₹66,520. Refurb cost is sharply heavier-tailed: a median of ₹905 sits under a p99 of ₹19,320. Most repairs are small, a few are severe, and those few are a genuine route to margin destruction, because refurb flows straight into write-offs. Neither column has a missing value.

![Acquisition cost distribution across all units](../figures/figure_01_acquisition_cost_distribution.png)

![Refurb cost distribution across all units](../figures/figure_02_refurb_cost_distribution.png)

**Checked by:** [`channel_cost_structure.sql`](../sql/data_audit/channel_cost_structure.sql) and the cost-shape pass in [`units_cost_shapes.py`](../scripts/figures/units_cost_shapes.py).

## Resolution: when has a unit's story ended?

**Rule:** a unit has resolved when it carries an exit — `sold`, `wholesale_liquidation`, `parts_harvest`, `recycle`, `write_off` or `abandoned_pre_listing`. A unit with no exit had not resolved when observation closed. It is **unfinished, not failed**: it is left out of both the numerator and the denominator of any outcome rate, and it is never treated as having resolved instantly.

**Why it matters:** 6,232 units — 22.5% of everything acquired — had not resolved at close. Counting them as failures would punish sellers whose newest stock simply had not had its turn, and that bias lands hardest on sellers who are growing, because their newest cohort is their largest.

**What the evidence showed:** 60.5% of units sold. The rest left through wholesale liquidation (4.0%), abandonment before listing (3.9%), parts harvest (3.5%), write-off (2.8%) or recycling (2.8%), or had not resolved.

**Checked by:** [`exit_state_and_censoring.sql`](../sql/data_audit/exit_state_and_censoring.sql).

## Liquidity contribution: a completion rate anchored on acquisition

**Rule:** liquidity contribution is **units sold ÷ units acquired**, computed only over units acquired early enough to have resolved: **on or before week 34**.

**Why it matters:** liquidity is a completion rate, and a completion rate is only honest over units that have had a full chance to complete. Anchoring on acquisition rather than on listings keeps abandoned units — capital lost before a buyer ever saw it — inside the denominator, where they belong.

**What the evidence showed:** a listing that does not sell is withdrawn after a fixed period. Of 3,635 listings that died unsold, 80.1% died at exactly 13 live weeks and the remaining 19.9% at 14, which is a fixed rule seen through weekly rounding — nothing died earlier, nothing later.

But a unit does not start that clock when it is bought. It starts when it is listed, and listing waits on refurbishment: a median of 12 days after acquisition, 38 days at the 99th percentile. A unit therefore needs roughly eighteen weeks, not thirteen, to be sure of resolving. The resolution data agrees. Units acquired up to week 34 had all but resolved by close — 4 of 11,656 still open — while from week 35 the unresolved share climbs quickly, to 22.6% of the week-39 cohort.

| Cut-off | Units in the liquidity base | Still unresolved at close |
| --- | ---: | ---: |
| Week 39 (13-week exposure only) | 15,750 | 581 (3.7%) |
| **Week 34 (exposure plus listing lag)** | **11,656** | **4 (0.03%)** |

The [journal entry on the censoring correction](analysis_journal.md#familiarization-the-censoring-correction--sized-and-bounded) set the cut-off at week 39 from the exposure window alone. That would have left 581 unfinished units in the denominator as non-sales — the very bias the gate exists to remove. This rule supersedes it.

**The gate belongs to the metric, not the dataset.** Acquisition is back-loaded, so the gate excludes the fattest part of the year, not a thin tail. Units acquired after week 34 remain fully admissible for revenue efficiency, which needs a resolved outcome rather than a full window, and for every cost, sourcing and density reading. Filtering them out globally would throw away evidence from questions that never needed the gate.

**When it cannot be read:** a seller who joined late, or bought little early in the year, may hold no units inside the gate. That cell returns **insufficient exposure** — a valid result, and a different one from deprioritise.

**Checked by:** [`exposure_window.sql`](../sql/data_audit/exposure_window.sql).

## Revenue efficiency: return per unit of capital-time

**Rule:**

```text
revenue efficiency = (realised margin − capital written off) ÷ capital-weeks
capital-weeks      = landed cost × weeks from acquisition to resolution
```

computed across **every unit a seller acquired**, not every unit they sold. Failed units carry their losses and their full capital burden.

**Why it matters:** this is a return measure, not a margin measure, and the difference is entirely the time term. Two sellers with the same margin are not equally valuable if one turns their stock over twice as often. And a calculation built only on completed sales flatters exactly the wrong sellers: it sees every success and none of the failures, and sellers who price too ambitiously look best of all, because their rare sales are unusually profitable.

**What the evidence showed:** dead stock is not expensive to buy — it is expensive to hold.

| Fate | Landed cost | Weeks held | Capital-weeks per unit |
| --- | ---: | ---: | ---: |
| Sold | ₹14,662 | 4.5 (1 to 129 days) | 63,732 |
| Died unsold | ₹12,819 | 15.6 (99 to 154 days) | 199,659 |

A failed unit costs slightly less to acquire and ties up about three times the capital-time. A seller whose stock fails one time in five has roughly 20% of their units consuming over 40% of their capital-time while producing nothing.

![Capital burden by fate: landed cost against capital tied up](../figures/figure_04_capital_weeks_by_fate.png)

**Still to be decided:** unresolved units have accrued capital-time without an outcome. The cleanest treatment is to exclude them under the same week-34 rule used for liquidity, but that has to be an explicit choice when the measure is built, not a default.

**Checked by:** [`revenue_efficiency_inputs.sql`](../sql/data_audit/revenue_efficiency_inputs.sql).

## Recovery: what a failed unit gives back

**Rule:** recovery is measured as a **fraction of landed cost**, not in rupees. A `recovery_value` of 0 on a write-off is a genuine zero and enters every average as zero. A blank `recovery_value` means no recovery applies, and never enters a recovery average.

**Why it matters:** ₹2,000 recovered is close to a total loss on a ₹30,000 unit and a respectable salvage on a ₹4,000 one. Rupees would rank sellers by what they stock, not by how well they recover.

**What the evidence showed:** no sale in the marketplace fell below its landed cost — all 16,762 covered it — so losses are never realised through price. They are realised entirely through the route a failed unit leaves by, and the routes return sharply different amounts, with ranges that do not overlap:

| Route | Recovered, % of landed cost |
| --- | ---: |
| Wholesale liquidation | 50% |
| Parts harvest | 31% |
| Recycling | 10% |
| Write-off | 0% |

On a typical unit of about ₹12,700, the gap between liquidating and writing off is worth ₹6,363. How well a seller disposes of failed stock is therefore a competence in its own right — and reading a failed unit's condition correctly is exactly what that competence consists of.

Abandonment before listing is the single most destructive fate. Those units recover 11%, but on a landed cost of ₹30,163 — more than double any other route — so each one destroys about ₹26,791. Across 1,086 units, that is roughly ₹29 million lost before a buyer ever saw the stock.

![Recovery by disposal route, as a share of landed cost](../figures/figure_05_recovery_by_exit_route.png)

**Checked by:** [`revenue_efficiency_inputs.sql`](../sql/data_audit/revenue_efficiency_inputs.sql).

## Positioning: where a seller chose to stand

**Rule:** a seller's price position is their **`entry_price` relative to the other listings in the same peer group** — never the current price, and never the category as a whole.

**Why it matters:** the entry price is the decision. The current price is that decision after the market moved underneath it. A seller who stood 30% above their peers and was later trimmed would, at current price, look as though they had priced sensibly all along. The evidence of the mistake would be erased by its own correction.

**What the evidence showed:** 87.4% of listings were never repriced. The 12.6% that were (3,073) moved down only, never up, and moved reluctantly — a typical cut of 7.3% of entry price, between 2.7% and 24.7%. A trim of that size leaves a seller who stood well above their peers still standing high, so overreach stays readable from the entry price.

Repricing reaches the slow movers, not a random subset of listings, so how often a seller reprices is not a measure of their skill. Whether a listing was repriced is, however, a candidate input to overreach: *stood high, was repriced, and still failed* is stronger evidence than price position alone.

**Checked by:** [`positional_inputs.sql`](../sql/data_audit/positional_inputs.sql).

## Peer-group density: when does a position mean anything?

**Rule:** positional readings are taken against **live** peer-group density in the mature part of the year, weeks 30 to 52, and only where the group is dense enough for position within it to be meaningful.

**Why it matters:** standing "high" in a group of four listings and in a group of a hundred are not the same claim. Lifetime listing counts badly overstate crowding, because listings enter and leave continuously; a buyer only ever chooses between what is live at that moment. Earlier weeks are sparse because supply was still building, and say nothing about crowding.

**What the evidence showed:** every peer group is well populated over its lifetime — the thinnest still had 125 listings — but live density tells a different story:

| Category | Mean live listings per group | Fewest live in a group |
| --- | ---: | ---: |
| Audio | 122 | not recorded |
| Cameras | 118 | not recorded |
| Lenses | 81 | not recorded |
| **Consoles** | **80** | **39** |
| Laptops | 44 | 2 |
| **Smartphones** | **38** | **4** |

Consoles never fall below 39 live listings, which makes them the clean read on crowding. Smartphones bought their breadth with density: 42 groups and the most seller × category cells, but a floor of four live listings, where position inside the group is close to meaningless.

**Still to be decided:** the minimum live density a positional verdict requires. The need for a gate is established here; the threshold is set when the value axes are built.

**Checked by:** [`positional_inputs.sql`](../sql/data_audit/positional_inputs.sql).

## Sourcing: count lots, not units

**Rule:** where a seller buys through auction, confidence in any sourcing verdict comes from the **number of lots** they bought, not the number of units.

**Why it matters:** auction stock arrives in sealed lots bought without inspection. If the units in a lot succeed and fail together, then a seller who bought four lots of eight has made four bets, not thirty-two — and no amount of volume diversifies that risk away. Treating unit count as sample size would score a dice roll as sourcing judgment, and penalise a sound buyer who drew two bad pallets.

**What the evidence showed:** lot identifiers sit on all 4,882 auction units and on no other unit — 608 lots, averaging eight units each. Lot failure rates pile up at both extremes: 53.6% of lots lost nothing, while 12.7% lost more than three-fifths of their contents. Under independent outcomes, nearly every lot would sit near the average. Lot size is flat across every failure band (7.9 to 8.9 units), so the disasters are ordinary lots that genuinely went wrong, not small lots where one unit swings the share.

The same clustering makes an auction-heavy seller's losses more volatile than their unit count suggests, which a reading built only on sold units would hide especially well.

**Still to be decided:** how many lots make a sourcing verdict confident enough to act on.

**Checked by:** [`auction_lot_clustering.sql`](../sql/data_audit/auction_lot_clustering.sql).

## Sourcing channel

**Rule:** a seller's sourcing cost is read against other units **in the same peer group**, so that a channel's cost is never confused with the models that channel happens to supply.

Direct-buyback abandonment is **excluded from every sourcing-competence reading**, and flagged wherever a measure touches it. That channel abandons 14.5% of units before listing, about twenty times the rate of any other channel, and its abandoned units do not look like repair failures: they carry roughly twice the acquisition cost of the buyback units that were listed, with ordinary repair costs — refurb running at 8% to 13% of acquisition, much the same as for listed units. A signal that tracks what a unit cost to buy rather than what it would cost to fix says nothing about how well a seller sources. The other four channels' abandonment behaves coherently and stays usable.

**Still open:** the root cause behind the buyback pattern is not yet established.

**Checked by:** [`buyback_abandonment.sql`](../sql/data_audit/buyback_abandonment.sql).

## Evidence thresholds

A number computed on a handful of observations is a rumour, not a reading. These floors apply wherever the measure appears:

| Reading | Minimum support |
| --- | --- |
| A category × outcome cell in an audit query | 20 units; smaller cells are flagged as thin |
| A seller's badge share within a category | 10 listings |
| A comparison of one seller across two categories | 15 units on each side |
| A lot's failure rate | 3 resolved units |
| Liquidity contribution | Units acquired on or before week 34 |
| A positional verdict | Minimum live peer-group density, threshold to be set |

## When the evidence runs out

Two outcomes are reported as results, never smoothed into a verdict:

- **Insufficient exposure** — the seller holds too few units inside the gates for the measure to be read.
- **No case found within the instrumented panel** — the panel was read and found no case for enabling, protecting or nudging. It is not a deprioritise, because three of the seven value axes are deferred in this pass, and a case could sit in one of them.

Keeping those two apart from a verdict is what stops "we looked and found nothing" from turning, quietly, into "there was nothing to find".
