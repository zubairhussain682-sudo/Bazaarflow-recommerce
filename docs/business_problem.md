# Business problem: where should seller support go?

## The concern

A marketplace for used and refurbished electronics lives or dies on its sellers. They source the phones, laptops, consoles, cameras, lenses and audio gear. They decide what to pay for a unit, what to fix on it and what to ask for it — and when it does not sell, the loss is theirs. The platform holds no inventory of its own. What it holds is a small set of levers that can make a seller more or less successful: an account manager's time, a promotional slot, a working-capital advance, a faster route to certification, a better place in front of buyers.

Those levers are finite, and they do not grow with the seller base. Across roughly 350 sellers and six categories, someone has to decide who gets them. Today that someone is a category team working from what it sees and hears — the sellers who call, the ones with big numbers, the ones who complain when a month goes badly. The platform suspects what most marketplaces at this stage suspect: that support follows the loudest voices rather than the best returns, and that some quiet, capable sellers are being left to fend for themselves.

That suspicion is where this analysis starts. It is not a finding, and nothing here assumes it is true.

## The question that replaced "who are our best sellers?"

> Which sellers are worth enabling, protecting, nudging or deprioritising — in which category, by what margin, and why?

The obvious first move is a leaderboard: rank sellers by sales, back the top, trim the bottom. It is quick and it feels objective. It also answers the wrong question. A ranking says *who*; the platform needs to know *what to do*, and two sellers sitting side by side on a leaderboard can need opposite things. One is held back by a certification gate the platform itself controls. Another is pricing above what its listings can carry. A third is doing well and needs nothing — or needs protecting, because a whole category has quietly come to depend on it.

So the analysis works at the grain where those differences actually show: **seller × category**. The same seller can deserve backing in phones and a difficult conversation in laptops, and an average across both would hide each.

## Why the tempting shortcuts fail

Each shortcut below produces a number that looks like seller performance and quietly measures something else.

| Tempting shortcut | What it actually confuses | Distinction required |
| --- | --- | --- |
| Sales or GMV per seller | Size with value — a large seller can destroy more capital than a small one earns | Return per unit of capital tied up, not volume |
| Sell-through on units that sold | Survivors with the whole inventory — a unit that never sells leaves no sale behind | Denominators anchored on units acquired, before the outcome is known |
| Recent unsold stock as failure | Units that have not had time to sell with units that tried and failed | Explicit censoring: unresolved is unfinished, not failed |
| Current price as the seller's pricing | Where a seller chose to stand with where the market later pushed them | The entry price, kept as the positioning decision |
| Units bought as the sample size | Many units from one auction lot with many independent purchases | Lots, not units, wherever outcomes travel together |
| Seller rating as seller quality | Reputation with what buyers can actually see | Buyers never see the seller; credibility reaches them only through ranking and the listing badge |
| No case for support, so deprioritise | A seller we looked at and found nothing for, with a seller we never built the instrument to read | "No case found within the instrumented panel", stated as exactly that |

The last row matters most. A seller wrongly deprioritised does not show up in the data as a mistake. Starved of support, they simply produce less, and the shortfall reads as confirmation that the call was right. Of every error this analysis can make, that is the one nobody would ever see — which is why deprioritising carries the highest evidence bar here, not the lowest.

## What this analysis can and cannot decide

The aim is to put platform support where it earns the most, and to say plainly where the evidence stops. Every seller × category cell resolves to one of four actions — enable, protect, nudge or deprioritise — with the trigger that put it there, the constraint or threat it names, and the observation that would prove it wrong. The [analytical framework](analytical_framework.md) sets out how those verdicts are reached.

Three limits are worth stating up front. This is a **diagnosis, not a forecast**: it stops at the prescription and does not model what a seller would do once supported. It **cannot see what buyers were shown** — there is no record of where a listing was ranked — so any reading of seller credibility rests on the badge and on behaviour, not on placement. And where a seller is too new, or holds too few fully observed units, the answer is **insufficient evidence**, reported as a result in its own right rather than forced into a verdict that would look decisive and mean nothing.

## Where this stands

The tables are loaded and checked, and a familiarisation pass has worked through every input the diagnosis will lean on: what units cost, how long capital sits in them, where losses are realised, how much supply had not resolved when observation closed, whether a seller's original pricing survives repricing, how crowded each competitive neighbourhood is, and whether auction purchases succeed and fail together. Each of those is recorded in the [analysis journal](analysis_journal.md), with the rules it produced in the [measurement methodology](measurement_methodology.md).

Scope has been set deliberately. The diagnosis covers **smartphones and consoles** — phones for resolution, with many competitive slots to read sellers across; consoles for robustness, with every neighbourhood dense enough to trust. It builds **four of the seven value axes**: liquidity contribution, revenue efficiency, premium capability and category-architecture contribution. Trust leverage was tested and deferred; stability and funnel efficiency are left for a later pass. The other four categories are outside this pass, not outside the method's reach.

What does not exist yet: no seller has been scored, ranked or assigned an action. The next step is building the four value axes at seller × category grain — each behind the exposure and density gates the familiarisation pass established — and only then reading verdicts off them.
