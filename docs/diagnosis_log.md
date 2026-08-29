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

## Familiarization: positional inputs — peer-group population, price divergence, live density

**Question:** The positional axis reads where a seller chose to stand relative to
their competitive neighbourhood. Three inputs have to be sound before that
reading is trustworthy: are peer groups populated enough for within-group
position to mean anything; does the original positioning decision survive as
evidence once prices start moving; and how crowded is a neighbourhood in
practice, given that crowding here is purely structural with no parameter to
inspect?

**Why these queries:** Each answers a way the positional axis could fail
silently. Peer-group population tests the denominator — position within a group
is noise if the group is thin. Entry-vs-current price tests evidence survival —
if repricing pulled every listing toward the market reference, the original
stand would be erased and overreach would be unreadable. Live density tests the
competitive reality — lifetime listing counts badly overstate crowding, since
listings enter and die continuously, so the honest measure reconstructs how many
substitutes were live at each point in the mature window (weeks 30–52; earlier
ticks are structurally sparse and carry no crowding evidence).

**Method:** (1) Two-level aggregation — listings counted per peer group, then
those counts summarized per category — since statistics about an aggregate need
the aggregate materialized first. (2) Three-way comparison of `current_price`
against `entry_price`, including an upward-movement case that should be
impossible, surfaced deliberately so a mechanism surprise couldn't hide; cut
depth normalized to entry price so moves are comparable across the price range.
(3) Interval join of listings against a generated week series (`week >= start AND
week <= end`), converting listing spans into per-week live states; NULL
`deactivated_at` treated as still-live through window close, preserved as
liveness rather than dropped.

**Result:** Peer-group structure matches design — phones 42 groups, laptops 21,
consoles 8, others 5 each; total ~24.4k listings; thinnest group 125 lifetime
listings, so nothing is starved on a lifetime basis. Evenness varies: the 5–8
group categories are near-uniform (max/min ratio 1.1), phones and laptops
genuinely varied (2.1, 2.0) — an allocation signature, not a market fact. Price
movement: 87.4% of listings unchanged, 12.6% (3,073) repriced down, zero
repriced up; typical cut 7.3% of entry price, bounded 2.7–24.7%. Live density in
the mature window, mean per group: audio 122, cameras 118, lenses 81, consoles
80, laptops 44, smartphones 38 — with minima of 39 (consoles), 4 (phones), 2
(laptops).

**Reading:** All three inputs clear, with one caveat. Entry price is sound as the
overreach input: repricing fired on a workable minority, moved down only
(mechanism confirmed), and moved reluctantly — a 7% trim leaves a seller who
stood 30% above their peers still standing high, so the original mistake is not
laundered by its own correction. Live density inverts with group count: consoles
is consistently dense (mean 80, never below 39) and is the clean crowding read
the scope cut assumed — now demonstrated rather than asserted. Phones bought
breadth by paying in density; its 42 groups yield the most seller × category
cells but the floor drops to 4 live listings, where within-group position is
close to meaningless.

**Impact on analysis:** Positional readings in phones require a minimum-density
gate — a verdict drawn from a 4-listing group cannot carry the weight of one
drawn from a 117-listing group. Threshold is a Phase 3 decision; the need for it
is established here. The two in-scope categories are complementary rather than
redundant: phones supplies resolution (many cells, some thin), consoles supplies
robustness (fewer cells, all dense) — each covers the other's weakness, which
strengthens the comparative claim. Note also that repricing is selected by an
age-AND-gap rule, so the 3,073 repriced listings are structurally the slow
movers, not a random subset. Repricing frequency is therefore not a
seller-competence signal (the rule is uniform across sellers), but the repriced
flag is a candidate input to the overreach signature, where "stood high,
repriced, still failed" is stronger evidence than price position alone.

**Open:** Minimum-density threshold not set. Whether repriced listings skew
toward non-sale exits is a diagnosis-phase question (an outcome slice, not a
distribution read) — hypothesis banked, not tested. The brief's ~50–60
live-per-group expectation is exceeded in four categories and undershot in
phones and laptops; the two in-scope categories sit at 38 and 80, on opposite
sides of it, so 50–60 should not be treated as a norm.

## Scope decision: trust leverage partially tested, deferred

**Question:** This pass operationalises four seller-value dimensions rather than
the full panel. Before accepting that boundary, one dimension left out deserved
a check — trust leverage, which asks whether a seller's credibility converts
into better outcomes. Losing it means losing a specific and useful diagnosis:
"this seller is held back by the certification tier," a lever the platform
directly controls. Worth confirming as a real trade rather than assuming it.

**Why we checked before deciding:** In this marketplace buyers never see who they
are buying from. A seller's reputation reaches the buyer through two routes only
— where the platform ranks their listings, and the Assured/Select badge on the
listing. The badge is by far the more directly measurable of the two, so it was
the sensible first test: does a seller's reputation actually determine whether
their listings earn Select? There was also a technical concern to rule out: if
reputation and the badge moved together too tightly, we could not tell whether
"Select listings sell better" means the badge helps or simply that better
sellers hold the badges — two findings requiring two different actions.

**Method:** Sellers active in phones and consoles were sorted by reputation into
four equal-sized bands (lowest quarter to highest), using rank rather than fixed
rating cutoffs so the bands reflect the actual spread rather than an assumed
scale. For each seller we measured the share of their listings carrying Select,
calculated within each category. Sellers with fewer than ten listings in a
category were excluded, since a badge share computed on a handful of listings is
noise. Crucially, we reported the range within each band, not only the average —
because the question is not whether averages rise but whether reputation
explains badge attainment, and that is answered by comparing variation between
bands against variation within them.

**Result:** Reputation moves badge attainment, but only slightly. From the
lowest-reputation quarter to the highest, the share of listings earning Select
rises from about 27% to 41% — fourteen points across the entire reputation
range, with the top two bands nearly identical (39% and 41%).

The spread inside each band is far larger. Among the highest-reputation console
sellers, individual badge rates run from 21% to 90%. Among the lowest-reputation
phone sellers, from 13% to 52%. Variation within a reputation band is roughly
four to five times the variation between bands — two sellers with near-identical
reputations can have completely different badge rates, and poorly-rated sellers
frequently out-earn well-rated ones.

**Reading:** Two conclusions, and one important limit on how far they reach.

The technical concern is resolved: reputation and the badge are clearly not
locked together, so badge effects and seller effects could be separated cleanly.
Trust leverage is identifiable and buildable.

The badge itself, however, turns out to be a weak read on the seller. Because
within-band variation swamps between-band variation, reputation explains only a
small share of who earns Select. Most of it appears driven by the listing itself
— where the unit was sourced and what condition it arrived in.

The limit, and it is the important part: this tests one of credibility's two
channels, not the dimension. Reputation also reaches buyers through platform
ranking, which operates earlier in the buying journey and is the broader carrier
of the two. We have measured nothing about that channel. So what is established
is narrow and specific — the badge is only loosely tied to the seller — and it
does not establish that credibility fails to convert into outcomes. That
question remains genuinely open. Reading it properly means comparing outcomes
for sellers of differing reputation at matched price and matched listing
conditions, across the funnel rather than at any single point.

**Decision:** Trust leverage is deferred, not discarded, and not disproven. The
cheaper and more legible half of the dimension was tested and came back weak.
Building the dimension on the remaining channel would require the
matched-comparison work described above — a substantially heavier and more
methodologically delicate construction than this engagement's timeline supports,
and one where mis-attribution is a known risk. The defer is therefore on cost
and remaining uncertainty, not on a finding that the dimension is thin. Should
this analysis be extended, trust leverage remains a live candidate with its
identifiability already confirmed — which is itself a useful result to carry
forward.

**Scope of this finding:** Both measurements cover phones and consoles only, the
two categories in immediate scope. Certification standards are deliberately
category-dependent — the badge is easier to earn where the platform can verify
condition reliably, which describes phones and consoles better than it describes
optics or audio. The finding should not be generalised to the other four
categories, where the badge's informativeness and credibility's role may differ
substantially. Those categories are likewise deferred rather than cut: outside
Bazaarflow's immediate concern for this pass, not outside the method's reach.

**What this costs, stated plainly:** Two diagnoses cannot be issued here. We
cannot flag "this seller is gated by certification" as a distinct finding, and
we cannot flag sellers whose performance is unstable over time rather than
simply weak (a separate deferred dimension). Consequently, where the analysis
finds no case for supporting a seller, that is reported as "no case found within
the instrumented panel" rather than as a final verdict — separating "we looked
and found nothing" from "we did not build the instrument that would have
looked."

**Open:** Whether credibility converts through platform ranking — the untested
half of this dimension. Funnel efficiency, which identifies where in the buying
journey a seller loses customers rather than only that they do, remains the
strongest candidate extension, not attempted here because it requires processing
the full interaction history at listing grain. Also open: this reading used band
extremes rather than a full within-band distribution; adequate for a scope
decision, but a finding carrying more analytical weight would warrant the
tighter measure.

## Familiarization: auction lot structure and outcome clustering

**Question:** Auction purchases are made as sealed batches — a seller bids on a
pallet of units without inspecting them. If the units in a batch turn out to
share a common condition problem, then a seller's losses arrive in clusters
rather than scattered independently across their inventory. That distinction
decides whether "this seller buys badly" is a judgment about their skill or a
description of their luck, which makes it load-bearing for any sourcing verdict.

**Why this matters before building anything:** If batch outcomes were independent
— each unit succeeding or failing on its own — then a seller buying in volume
would see good and bad units average out, and auction would simply become the
cheapest reliable channel. Sourcing would stop being a competence and become an
obvious arbitrage. If outcomes cluster, the arithmetic changes completely: a
seller who bought four batches of eight units has made four bets, not
thirty-two, and no amount of volume diversifies that risk away. Scoring their
dead-stock rate as sourcing judgment would then be scoring a dice roll.

**Method:** Two cuts. First, confirming the batch identifier is populated only
where it should be, so any clustering found is genuinely about auction purchases
and not contamination from another channel. Second, calculating each batch's
failure rate — the share of its units that resolved without selling — and
looking at how those rates are distributed across batches. Units still
unresolved at the close of the observation window were excluded from the
calculation entirely, since not-yet-sold is not the same as failed. Batches with
fewer than three resolved units were dropped as too thin to produce a meaningful
rate.

**Result:** Batch identifiers are cleanly scoped — present on all 4,882 auction
units and absent from all 6,960 buyback, 6,899 retail-return, 5,483 trade-in and
3,491 surplus units. 608 distinct batches, averaging 8 units each.

Batch failure rates are concentrated at both extremes. 53.6% of batches (260)
came through with zero failures. At the other end, 7.8% (38 batches) lost more
than three-fifths of their units and a further 4.9% (24 batches) lost more than
four-fifths. The middle bands are comparatively sparse: 14.2%, 10.7% and 8.7%
across the 1–20%, 21–40% and 41–60% ranges.

**Reading:** That two-tailed shape is the finding. If units failed independently
at the overall rate, nearly every batch of eight would land somewhere near that
average — a batch losing seven of its eight units would require seven separate
misfortunes in a row and would be almost unheard of. Instead we see 62 batches
where the majority of the contents failed, alongside a large population of
completely clean batches. Outcomes within a batch clearly move together: a batch
tends to come good or come bad as a unit.

Average batch size is flat across every failure band (7.9 to 8.9 units), which
rules out the obvious alternative explanation — the disastrous batches are not
small ones where a single unit swings the percentage, they are ordinary-sized
batches that genuinely went wrong.

**Impact on analysis:** Sourcing competence cannot be read from a seller's
dead-stock rate alone. It must account for how many batches a seller bought, not
how many units. A seller with thirty-two auction units acquired across four
batches provides four independent observations, not thirty-two — treating unit
count as sample size would badly overstate confidence in that seller's sourcing
verdict, and would penalise a sound buyer who drew two bad pallets. Sellers with
high auction volume spread across many batches can be assessed with reasonable
confidence; sellers with few batches cannot, regardless of unit count.

This also affects margin assessment. Because failures arrive in clusters
traceable to single purchases, a seller's exposure to loss is more volatile than
an independent-outcomes view would suggest. For auction-heavy sellers in
particular, looking only at units that successfully sold gives an especially
distorted picture, since the units that did not sell are concentrated rather
than dispersed.

**Open:** Batch counts per seller, and the threshold at which batch volume
becomes sufficient for a confident sourcing verdict, are decisions for the
analysis phase rather than readings taken here. Whether failure clustering
differs between the two categories in scope has not been examined.

## Familiarization: revenue efficiency inputs — capital residence, sale values, and the loss side

**Question:** Revenue efficiency asks how much return a seller generates per unit
of capital tied up, over time. Before that can be computed, three inputs need
checking. Two of them had never been examined at all: how long capital actually
sits in a unit before it resolves, and what units sell for. The third emerged
from the second — if sale prices never fall below cost, then losses must be
realised somewhere else, and that somewhere had to be found.

**Why these queries:** Efficiency is a return measure, not a margin measure, and
the difference is entirely the time term. Two sellers with identical margins are
not equally valuable to the platform if one turns their stock over four times a
year and the other twice — the faster seller generates four times the
transaction activity from the same inventory base, which is what platform
support is ultimately allocated against. That makes holding duration the
denominator of the whole dimension, and it had not been looked at.

The known weakness of this measure is that it flatters. A unit that never sells
generates no sale record, so a calculation built only on completed sales sees
every success and none of the failures — and the distortion is worst precisely
for sellers who price too ambitiously, since their occasional sales are
unusually profitable. Correcting that requires knowing what the failures
actually cost, which is why the loss side had to be measured directly rather
than assumed.

**Method:** Holding duration measured as the span between acquisition and
resolution, split by how the unit ended, with capital burden expressed as cost
multiplied by weeks held — the actual denominator term. Units still unresolved
at the close of the observation window were excluded rather than counted as
instant: unresolved is unfinished, not fast, and including them would make every
seller appear quicker than they are. Sale values read at the grain margin will
eventually be computed, joined from orders through listings to the originating
unit. Recovery measured as a fraction of landed cost rather than in rupees,
since ₹2,000 recovered is near-total loss on a ₹30,000 unit and a reasonable
salvage on a ₹4,000 one.

![capital burden by fate: dead stock costs no more to buy but consumes ~3x the capital-time](../analysis/plots/capital_weeks_by_fate.png)

![recovery by disposal route: wholesale 50%, parts 31%, recycle 10%, write-off 0%](../analysis/plots/recovery_by_exit_route.png)

**Result:** Holding duration. Units that sold resolved in 4.5 weeks on average,
ranging from a single day to 129 days. Units that died did not: the fastest took
99 days and the slowest 154, averaging 15.6 weeks. There is a hard floor —
nothing fails quickly, because a listing must exhaust its full exposure period
before it is withdrawn.

Capital burden. Dead units are marginally cheaper to acquire and prepare than
units that sell (₹12,819 against ₹14,662). But they consume roughly three times
the capital-time: 199,659 rupee-weeks per unit against 63,732. The entire
difference is duration.

Sale values. Plausible against costs in every category, from audio (₹9,755
average sale on ₹4,721 landed cost) to laptops (₹50,954 on ₹23,625). Of 16,762
completed sales, none sold below its landed cost.

The loss side. Losses are realised entirely through the disposal route a failed
unit takes, and those routes differ sharply in what they return: wholesale
liquidation recovers 50% of landed cost, parts harvest 31%, recycling 10%, and
write-off nothing. The ranges are tight and do not overlap. Units abandoned
before ever being listed recover 11% — but on a landed cost of ₹30,163, more
than double any other route, destroying ₹26,791 per unit.

**Reading:** The capital-burden gap is the important finding, and it is not
obvious from cost alone. Dead stock is not expensive to buy — it is expensive to
hold. A failed unit ties up ordinary money for three and a half times as long as
a successful one and returns a fraction of it. Put concretely: a seller whose
stock fails one time in five has roughly 20% of their units consuming over 40%
of their capital-time while producing nothing.

This is why a calculation based only on completed sales misleads so badly here.
It omits not just the losses but the largest consumers of capital-time in a
seller's inventory, understating the denominator while inflating the numerator.
Both errors run in the same flattering direction.

The zero below-cost sales is a structural fact worth holding: pricing has a
floor at landed cost, so no sale in this marketplace loses money. Loss-cutting
still happens — a seller with stock that will not move lets it age out and
disposes of it — but it happens through the disposal route, never through the
sale price. The two decisions stay cleanly separated, which means pricing
behaviour reads as pure positioning intent, and how well a seller disposes of
failed stock is measurable as a competence in its own right. On a typical
₹12,700 unit that competence is worth ₹6,363 — the difference between
liquidating and writing off.

**Impact on analysis:** Revenue efficiency must be calculated across every unit a
seller acquired, not every unit they sold, with failed units carrying their
losses and their full capital burden. Anything else reproduces the flattery
described above. Capital burden must be cost multiplied by time held, not cost
alone, since duration is where dead stock does its damage.

Abandonment now demands particular care. At 1,086 units destroying ₹26,791 each,
it represents roughly ₹29 million of capital lost before those units ever
reached a buyer — larger than write-off and recycling combined, and the single
most destructive fate in the dataset. It is also concentrated in one sourcing
channel where we have already established that abandonment does not behave like a
genuine commercial decision. That combination means the exclusion previously
placed on that channel's abandonment figures is not a minor caveat: applied
loosely, it would push sellers using that channel to the bottom of the
efficiency ranking for reasons that say nothing about how well they operate.

**Open:** Whether disposal routes are chosen by sellers or determined by unit
condition has not been examined, and it matters — if the route is dictated by
what the unit is rather than what the seller decides, disposal is not a
competence and cannot be credited as one. Censored units have accumulated
capital-time without a resolution; the cleanest treatment is to exclude them
under the same exposure rule used elsewhere, but that should be an explicit
choice when the measure is built rather than a default.
