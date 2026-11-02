# Analytical framework

**Decision → cell → panel → verdict** is a sequence of questions, not a scoring pipeline.

- **Decision** — what the platform is actually choosing between: where finite seller support goes.
- **Cell** — the grain at which that choice is made: one seller in one category.
- **Panel** — what the evidence says that seller creates in that category, and what that creation exposes.
- **Verdict** — the action the panel supports, the trigger behind it, and the observation that would overturn it.

The order matters. Reach for a verdict before the panel is sound and the analysis turns into a ranking with extra words. Build the panel without a decision in mind and it becomes a dashboard nobody acts on.

## The unit of decision: seller × category

A seller is not one business. Someone who buys phones back from consumers and refurbishes them, and also flips laptops bought in pallets at auction, is running two operations with different costs, different buyers and different ways to fail. Averaging across them would produce a seller who exists nowhere.

So every reading is made at **seller × category**, and the seller-level view is assembled afterwards from the cells, not the other way round. That has a cost: many cells are thin, and a thin cell cannot carry a verdict. The framework accepts that cost rather than hiding it — *insufficient evidence* is an outcome, not a failure of the method.

## Four action families, each with a trigger

Every cell resolves to one of four families. They are families, not labels: each splits into distinct triggers, and the trigger decides the prescription.

**Enable — unrealised capability behind a removable constraint.** The seller can do more than they are doing, and something specific is in the way. That something must be named: a certification gate, thin exposure, a demand position the seller has not reached, a sourcing limitation, or listing quality. Five constraints, five different prescriptions. "A good seller, give them more" is a compliment, not a plan.

**Protect — realised value under threat.** The threat can face the seller — margins collapsing, a sustained decline, a seller who might leave — or the platform. The second kind is easy to miss: a seller carrying a large share of a category's liquidity, with no bench behind them, can warrant protection while doing perfectly well. The value is real; the exposure is the platform's.

**Nudge — misallocation.** The seller is fine. Where they stand is not. A nudge resolves to pricing, positioning or sourcing, and it is the most delicate action on the list, because it asks a seller who trusts the platform to change something that may be working for them.

**Deprioritise — the residual.** Reached only after enable, protect and nudge have each been looked for and ruled out. It is a rationing decision about platform support, not a judgment of the seller.

## Why the evidence bar runs backwards

The four actions do not cost the same when they are wrong, and the bar each one must clear follows that cost.

| Wrong call | What it costs | How visible the mistake is |
| --- | --- | --- |
| Enable | Support spent on a seller who could not use it | Visible — the seller does not grow |
| Protect | Effort defending value that was never under threat | Moderately visible |
| Nudge | A trusting seller pushed off something that was working | Visible, and damaging to the relationship |
| Deprioritise | A seller who would have grown, starved of what they needed | **Invisible** — a starved seller produces no evidence of what they would have done |

Deprioritising feels like the action that needs the least proof — the seller is not doing much anyway. It is the opposite. A wrong deprioritisation generates no counterfactual: the seller simply does less, and their decline looks like confirmation. That is why it is the last resort rather than the default, and why a cell the panel cannot read is reported as *no case found within the instrumented panel*, never quietly filed as a deprioritise.

## The diagnostic panel

Verdicts are read off a panel with two kinds of instrument. A **value axis** measures something the seller creates — and still says something with every other reading removed. A **risk modifier** measures an exposure that a value axis generates, and cannot be high where its parent axis is absent.

### Value axes

| Axis | The question it asks | What it needs to be read fairly |
| --- | --- | --- |
| Liquidity contribution | Does the seller turn what they acquire into sales? | Every unit acquired, with its date, and enough time for each to resolve |
| Revenue efficiency | How much return does the seller make per unit of capital tied up, over time? | Acquisition and refurb cost, sale value, time held, and what failed units recovered |
| Premium capability | Can the seller stand and sell in the upper price zones of their neighbourhood? | Price position relative to peers, and outcomes by zone |
| Trust leverage | Does the seller's credibility turn into better outcomes? | Reputation, the listing badge, and outcomes compared at matched price and condition |
| Stability | Is the seller's performance consistent, or does it come in spikes? | Timestamped outcomes, so variation over time can be measured |
| Category-architecture contribution | Does the seller fill thin parts of a category where buyers want to buy, or pile into crowded ones? | Neighbourhood density over time, and where demand sits |
| Funnel efficiency | Where in the buying journey do the seller's listings lose buyers? | Stage-by-stage events at listing grain |

### Risk modifiers

| Modifier | Parent axis | What it is |
| --- | --- | --- |
| Dependency | Liquidity contribution | The platform's exposure to a seller who carries a large share of a category's liquidity — liquidity seen from the platform's side |
| Overreach | Revenue efficiency | Capital committed above what the seller's credibility and stock support — efficiency's negative tail |
| Commodity trap | Liquidity and efficiency together | Concentration in crowded, price-compressed, low-margin neighbourhoods, including crowding the seller causes against themselves |

## How the panel turns into a verdict

Triggers are read off combinations, not single readings. The clearest example is the one that separates the two kinds of nudge:

| | Sells well | Sells poorly |
| --- | --- | --- |
| **Buys well** | A candidate to enable or protect | Nudge the positioning — the stock is good, the stand is not |
| **Buys poorly** | Nudge the sourcing — they can sell, but pay too much to start | A deprioritise candidate, once every other family is ruled out |

That table only exists if what a seller paid, what they spent making the unit sellable, and what happened to it afterwards are all kept as separate facts. Collapse them into one margin figure early and the two nudges become indistinguishable — which is why margin is always derived in analysis, never stored.

## Four principles

1. **Anchor denominators before the outcome.** A rate built on units that sold sees every winner and no loser. Liquidity is anchored on units acquired; revenue efficiency on every unit, failed ones included.
2. **Normalise for what the seller did not choose, never for what they did.** Category price levels, a model's age, how long a unit has been observable — these are adjusted for. Pricing, sourcing channel and where a seller stands are the decisions being judged, and adjusting them away would erase the evidence.
3. **Decompose before ranking.** A single score hides which part of the panel drove it, and the action depends on exactly that.
4. **Declining to judge is a valid output.** A cell without enough evidence says so. A forced verdict on thin evidence looks decisive and is worse than none.

## Scope of this pass

**Categories: smartphones and consoles.** The two complement each other. Phones offer resolution — 42 competitive neighbourhoods, and the most seller × category cells — but some neighbourhoods run thin. Consoles offer robustness — only eight neighbourhoods, but every one of them dense. Each covers the other's weakness, which makes a comparison between them stronger than either alone.

**Axes: four of seven.** Liquidity contribution, revenue efficiency, premium capability and category-architecture contribution are built. Three are deferred, each for a stated reason:

- **Trust leverage** — the badge half was tested and found to be only loosely tied to seller reputation. Reading the ranking half properly needs matched comparisons across the funnel, which this pass cannot support. Its identifiability is confirmed; it is deferred, not disproven.
- **Stability** — deferred to a later pass.
- **Funnel efficiency** — the strongest candidate for extension, deferred because it needs the full interaction history processed at listing grain.

**What that costs.** Two diagnoses cannot be issued: "this seller is held back by certification", and "this seller is unstable rather than weak". Where the panel finds no case for supporting a seller, the verdict says *no case found within the instrumented panel* — so "we looked and found nothing" is never mistaken for "we never built the instrument that would have looked".

## Where the framework ends

The framework produces prescriptions with their triggers, their named constraints and their falsification conditions. It does not estimate what an intervention would achieve, does not rank sellers against each other across categories, and does not turn the panel into a single score. Those would each claim more than the evidence supports — and the point of the exercise is to know exactly how much it supports.
