# Analysis journal

This is the working record of the analysis, in the order the reasoning happened. Each entry starts from something we needed to know before we could trust a reading of any seller, and ends with what the answer changed. Some entries overturn earlier ones. Where that happened, the later entry says so, and the earlier one keeps its original reasoning rather than being quietly rewritten.

No seller has been scored yet. Every entry so far asks whether an input can carry the weight we intend to put on it, because these verdicts decide where a seller's support comes from, and a verdict built on an input nobody checked does more harm than no verdict at all. The rules these entries produced are collected in the [measurement methodology](measurement_methodology.md).

## 1. Where the supply sits: units by category

*Familiarisation · units table · all six categories, as a structural check*

**Question:** how is supply spread across the six categories, and what does that spread let the diagnosis see?

**Why it matters:** how many units and models a category holds decides how finely we can read the sellers in it. Where there is little to compare, a verdict runs thin before it runs wrong, and we needed to know in advance where that would happen.

**What we found:** supply sits in two tiers. Smartphones (7,701 units, 27.8%) and laptops (5,562, 20.1%) lead. Lenses, consoles, cameras and audio cluster tightly at about 13% each. Model breadth varies far more sharply: phones span 21 models, laptops 7, the rest 5–6.

**What it means:** the four-way tie invites a reading of four equally popular categories, and that reading would be wrong. The clustering is structural, not a market signal. Supply was allocated to competitive-neighbourhood fragmentation, not category popularity, so the tie says nothing about demand.

Breadth is the fact we can bank. It counts the distinct competitive slots a category offers, though not how full each one is. Density can't be read from this table; it needs the peer-group denominator from listings ([entry 7](#7-can-we-read-where-a-seller-chose-to-stand)). For the diagnosis, phones offers the most cells and the highest resolution, which is one reason it is one of the two categories we chose. The five-model categories will run thin, and there "insufficient evidence" is the correct, expected answer rather than a shortfall.

**What we did not conclude:** seller counts per category (phones 145 … lenses 83) measure participation, meaning presence in a category, double-counted across categories. They are neither distinct-seller totals nor intensity. This table supports no claim about concentration or seller value. A mean of units per seller would hide exactly the skew that matters, so it is deliberately not reported.

## 2. How stock is sourced: units by channel

*Familiarisation · units table · all categories, as a structural check*

**Question:** is supply spread across sourcing channels or dominated by one, and does access to each channel behave the way we expected?

**Why it matters:** if one channel carried most of the stock, sourcing would be a corner of the analysis rather than a dimension of it. If access were gated to the largest sellers, anything we later attributed to channel would really be seller size under another name.

**What we found:** five channels, fairly even: buyback 25.1%, retail-return 24.9%, trade-in 19.8%, auction 17.6%, surplus 12.6%. Seller participation is near-flat too, with about 330 sellers each in buyback, retail-return and trade-in, 261 in surplus and 182 in auction.

**What it means:** no channel dominates supply, so how a seller sources is a live variable across the whole seller base. Access does lean (auction and surplus are the least-touched), but it is nowhere near a hard "large sellers only" wall. Channel access is a lean, not a gate.

One caveat we are carrying forward: this is participation (how many sellers appear in a channel), not intensity (how much of a seller's volume it carries). The concentration question belongs to a seller-level read of channel mix, where the right denominator lives.

**What surprised us:** pre-listing abandonment is concentrated in direct buyback, which accounts for about 93% of all abandonments. We had expected the blind channels to abandon most. We logged it as a live anomaly. [Entry 3](#3-does-sourcing-channel-change-a-sellers-economics) thought it had explained it, and [entry 4](#4-is-buyback-abandonment-real) showed it had not.

## 3. Does sourcing channel change a seller's economics?

*Construction-level check · units table · all categories, deliberately un-scoped*

**Question:** before trusting any reading of margin or sourcing competence, does a seller's sourcing channel behave as a distinct economic lever, and if so, in what way?

**Why it matters:** two sellers can list the same phone at the same price and be running very different businesses underneath, depending on what each paid to get it. If channel moves that cost, margin is a real axis of seller value. If channel also moves how *predictable* that cost is, sourcing becomes a risk-management skill we could read and reward.

**What we found:** channels separate cleanly on cost level. Direct buyback is highest (mean landed cost ₹21,973) and auction lowest (₹9,013), with trade-in, surplus and retail-return in between. They do not separate on predictability. The relationship between acquisition and refurb cost is uniformly moderate-positive across all five channels (0.42–0.52), and landed-cost spread does not follow the expected pattern: buyback, which should be the most predictable, carries the widest spread (₹19,743).

**What it means:** the squeeze is real. Two sellers listing the same model can carry materially different cost floors depending on how they sourced, so margin is a genuine axis of seller value, not a restatement of price. But the intuition that blind channels carry unpredictable cost while inspected channels are reliable does not hold in this marketplace. Channel tells you how expensive, not how risky.

At this point we also believed we had explained the anomaly from [entry 2](#2-how-stock-is-sourced-units-by-channel). Buyback's concentration of pre-listing abandonment looked like the downstream symptom of its wide landed-cost spread: a wider distribution has a fatter tail past the point where refurb exceeds viable resale, so the abandonment rule fires hardest there. One cause, two visible effects. [Entry 4](#4-is-buyback-abandonment-real) tested that explanation, and it did not survive.

**What this changed:**

- **Kept:** channel cost level as an input to the buys-well reading, that is, whether a seller sourced cheaply and cleanly. The foundations for margin and revenue efficiency are intact.
- **Removed:** channel as a risk-profile instrument. Sourcing sophistication can't be read from how a seller manages cost variance by channel, because that variance signature isn't present. The buys-well diagnosis rests on cost level and outcomes, not on risk management.

So channel is a real but single-dimensional lever: level, not risk. Sourcing-competence claims have to stay scoped to "sourced cheap and clean" and must not overreach into "managed blind-channel risk well". The next step returned to the two diagnosis categories, phones and consoles, and the cost and price columns the value axes consume.

**Why this one ran wide:** this check covered all six categories on purpose. It characterises marketplace-wide cost structure, which does not depend on category, and narrowing it to two categories would have weakened the read for no gain. Scope narrows for diagnosis; it stays wide for structural checks.

## 4. Is buyback abandonment real?

*Data-integrity check · units table · all categories*

**Question:** direct buyback shows a 14.5% pre-listing abandonment rate, roughly 20× every other sourcing channel. Before we let abandonment count as a signal of sourcing quality, is this real seller behaviour or an artifact in the data?

**Why it matters:** abandonment is the most expensive thing that can happen to a unit. The seller pays for it, and no buyer ever sees it. If the pattern is real, buyback sellers are making costly mistakes we should be able to see. If it isn't, every seller who sources through buyback would be marked down for something they never did.

**What we did:** two cuts on the units table. First, the cost signature of each channel by fate. Second, buyback broken out by category × fate against an all-category cost baseline, to test whether the pattern is genuine or just category mix, with abandoned units skewing toward expensive categories.

**What we found:** the other four channels abandon coherently. Their abandoned units are the ones where refurb costs more than the unit can recover (a refurb-to-acquisition ratio above 1). Buyback inverts that. Its abandoned units carry higher acquisition cost and low, in-line refurb (a ratio of about 0.11).

The acquisition-cost gap holds within all six categories. Abandoned buyback units run about 2× the acquisition cost of listed ones, consistently and with no thin-cell noise, so this is a real within-category pattern, not a composition effect. But refurb-to-acquisition stays uniformly low (about 0.08–0.13) and nearly identical between abandoned and listed units. These are not units killed by expensive repairs.

**What it means:** this does not hold together as seller behaviour. No operator harvests a cheaply repairable unit for parts because it was expensive to buy. They would list it and try to recover the outlay. And the effect is implausibly uniform: a clean ~2× multiple across all six categories, where real sourcing behaviour would vary by category and by operator. A pattern that regular is a signature of the upstream data pipeline, not the market. Buyback's abandonment flag appears tied to acquisition cost rather than repair economics.

It also undoes the explanation [entry 3](#3-does-sourcing-channel-change-a-sellers-economics) settled on. That account had buyback's wide cost spread pushing units past the point where refurb exceeds resale. Buyback's abandoned units are not refurb-heavy, so that is not what is happening.

**What this changed:** buyback abandonment can't serve as a "buys badly" or sourcing-competence signal, because it tracks acquisition price, not sourcing skill. Any metric that leans on it, such as liquidity contribution or the buys-well/sells-well sourcing read, must exclude or flag buyback. The anomaly is contained: the other four channels' abandonment data is coherent and usable.

**What it left open:** confirm against the upstream data-capture logic before finalising. The behavioural evidence is strong, but the root cause should be verified at source.

## 5. What units cost, and how much is unfinished

*Familiarisation · units table · population level*

**Question:** do the continuous cost columns (acquisition, refurb and recovery) match the structure the model intends? And how much of supply was still unresolved when the observation window closed? That unresolved share is the censoring the liquidity metric will have to correct for.

**Why it matters:** refurb cost feeds the write-off term in revenue efficiency, so its shape decides whether a bad repair can genuinely wreck a seller's margin. And every unit still unresolved at the close is a unit that could be mistaken for a failure.

**What we did:** drew each cost column's shape through the Python harness (SQL pull → ECDF or histogram, chosen by skew). Each column was pulled in its own scope, so that what a NULL means in that column was preserved. `recovery_value` was filtered to `IS NOT NULL`, so its shape describes actual recoveries rather than a blend of not-applicable and genuine zero. Exit-state spread and the censored count were read in SQL, since they are a table, not a picture.

![acquisition_cost distribution](../figures/figure_01_acquisition_cost_distribution.png)

![refurb_cost distribution](../figures/figure_02_refurb_cost_distribution.png)

![recovery_value distribution, recovery-bearing exits](../figures/figure_03_recovery_value_distribution.png)

**What we found:**

- `acquisition_cost` is right-skewed (median ₹8,591, p90 ₹28,231, p99 ₹66,520, skew 2.7).
- `refurb_cost` is sharply heavy-tailed (median ₹905, p99 ₹19,320, skew 6.4).
- `recovery_value` on recovery-bearing exits (n = 4,721) is right-skewed (median ₹1,993, skew 3.0).

Neither acquisition nor refurb has any NULLs. By exit state:

| Exit state | Share |
| --- | ---: |
| Sold | 60.5% |
| Unresolved / censored | 22.5% (6,232) |
| Wholesale liquidation | 4.0% |
| Abandoned pre-listing | 3.9% |
| Parts harvest | 3.5% |
| Write-off | 2.8% |
| Recycle | 2.8% |

**What it means:** the cost columns behave as the model intends. The refurb heavy tail (mostly small, occasionally catastrophic) is the real mechanism, not an artifact. That matters downstream: because refurb feeds the write-off term in revenue efficiency, the catastrophic tail is a genuine path to margin destruction.

But the number that dominates this entry is 22.5%. More than a fifth of all units had been acquired and were still unresolved when the window closed at week 52.

**What this changed:** that 22.5% is the denominator-honesty fact for liquidity contribution. Counting those units as sell-through failures would punish sellers whose newest stock simply hadn't had time to resolve. That bias falls hardest on scaling sellers, whose largest cohort is also their newest. Liquidity has to be gated on fully exposed cohorts, not on raw acquired-versus-sold. 22.5% is the size of the correction, and we carry it forward.

**What it left open:** this was population-level familiarisation only. There was no per-category or per-seller cut, and nothing about seller value was read here. The recovery shape covers only recovery-bearing exits; write-off zeros and not-applicable NULLs are separate facts on the exit-state table, not part of this distribution.

## 6. Sizing the censoring correction

*Familiarisation · units and listings · exposure window and acquisition timing*

**Question:** 22.5% of units were unresolved when the observation window closed at week 52. Liquidity contribution is a completion rate (units sold ÷ units acquired), so unresolved units can't sit in its denominator as failures. Two things had to be pinned down before that correction could be built: how much supply sits inside the danger zone, and exactly where the exposure boundary falls.

**Why it matters:** set the boundary too late and growing sellers carry unfinished stock as if it had failed. Set it too early and we throw away evidence we could have used. Either way, the error lands on real sellers' verdicts.

**What we did:** two cuts. (1) Acquisition timing across the 52 weeks, bucketed by week with a running cumulative share, to see the shape of the growth curve and size the supply acquired late. (2) The empirical exposure window, measured as live duration (`deactivated_at − created_at`) on listings that died unsold. These were joined to units and filtered on `exit_type <> 'sold'`, so that sale-deaths (fast, good outcomes) don't contaminate the measurement of staleness-deaths.

**What we found:** acquisition is monotonically back-loaded. It starts at 52 units in week 0 and climbs to 1,083 in week 51, and weeks 44–51 alone carry about 30% of all supply. The cumulative share at week 39 is 56.8%, so 43.2% of supply was acquired inside the final 13 weeks.

The exposure window is not approximate. Of 3,635 listings that died stale, 80.1% died at exactly 13 live weeks and 19.9% at 14, which is weekly-tick rounding of a fixed threshold. Nothing dies earlier or later. Listing deactivation is a hard 13-week rule.

**What it means:** the 13-week exposure window is confirmed empirically, not borrowed from spec, so the fully exposed cutoff at week 39 (52 − 13) is exact. Because acquisition accelerates through the year, the gate does not trim a thin tail; it excludes the fattest part of the distribution. That 43.2% is a direct consequence of the marketplace growing, not a data problem.

**What this changed:** liquidity contribution computes only over units acquired on or before week 39, roughly 15,700 fully exposed units. Crucially, the gate attaches to the metric, not to the dataset. Units acquired after week 39 remain fully admissible for revenue efficiency (which needs a resolved outcome, not a full window), for every cost and sourcing read, and for peer-group density. Applying the exposure filter globally would discard real information from questions that never needed it.

What remains is not a loss of supply but a loss of power at seller × category grain. Small or late-joining sellers may hold no fully exposed units at all, which returns "insufficient exposure". That is a valid output, and structurally distinct from deprioritise. Phones and consoles, the two categories in scope, are best placed to absorb the gate: phones because it has the densest cells, consoles because it is over-provisioned.

**What it left open:** exposure-gated cohort sizes at seller × category grain are a diagnosis-phase question, not read here. The exit-type mix among stale deaths (how dead stock is disposed of: liquidation, parts, write-off or recycle) is a separate thread feeding revenue efficiency's recovery term, and it was not pursued in this pass.

**Revision, 3 November 2026: the cutoff moves to week 34.** The week-39 cutoff above counts thirteen weeks from acquisition. But a unit's thirteen weeks only begin once it is listed, and listing comes a median of 12 days after acquisition (38 days at the 99th percentile). Cut at week 39, 581 of 15,750 units (3.7%) were still unresolved when observation closed. They would sit in the liquidity denominator as non-sales, which is the very bias this gate exists to remove, landing again on growing sellers. Cut at week 34, 4 of 11,656 remain unresolved. Liquidity contribution now gates on acquisition on or before week 34. The reasoning above is kept as it stood when it was written; the rule and its evidence are in the [measurement methodology](measurement_methodology.md#liquidity-contribution-a-completion-rate-anchored-on-acquisition).

## 7. Can we read where a seller chose to stand?

*Familiarisation · listings and price history · peer-group population, price divergence, live density*

**Question:** the positional axis reads where a seller chose to stand relative to their competitive neighbourhood. Three inputs have to be sound before that reading can be trusted. Are peer groups populated enough for a position within them to mean anything? Does the original positioning decision survive as evidence once prices start moving? And how crowded is a neighbourhood in practice, given that crowding here is purely structural, with no parameter to inspect?

**Why it matters:** each of these is a way the positional axis could fail silently.

- **Peer-group population tests the denominator.** A position within a group is noise if the group is thin.
- **Entry versus current price tests whether the evidence survives.** If repricing pulled every listing toward the market reference, the original stand would be erased and overreach would be unreadable.
- **Live density tests the competitive reality.** Lifetime listing counts badly overstate crowding, because listings enter and die continuously. The honest measure reconstructs how many substitutes were live at each point in the mature window, weeks 30–52. Earlier ticks are structurally sparse and carry no evidence about crowding.

**What we did:**

1. A two-level aggregation: listings counted per peer group, then those counts summarised per category. A statistic about an aggregate needs the aggregate materialised first.
2. A three-way comparison of `current_price` against `entry_price`. It included an upward-movement case that should be impossible, surfaced deliberately so that a surprise in the mechanism couldn't hide. Cut depth was normalised to entry price, so moves are comparable across the price range.
3. An interval join of listings against a generated week series (`week >= start AND week <= end`), turning listing spans into per-week live states. A NULL `deactivated_at` was treated as live through the window's close, preserved as liveness rather than dropped.

**What we found:**

- **Population.** Peer-group structure matches design: phones 42 groups, laptops 21, consoles 8, the others 5 each, across about 24.4k listings. The thinnest group still held 125 lifetime listings, so nothing is starved on a lifetime basis. Evenness varies. The categories with 5–8 groups are near-uniform (max/min ratio 1.1), while phones and laptops are genuinely varied (2.1 and 2.0). That is an allocation signature, not a market fact.
- **Price movement.** 87.4% of listings never changed price, 12.6% (3,073) were repriced down, and none was repriced up. The typical cut was 7.3% of entry price, bounded between 2.7% and 24.7%.
- **Live density.** Mean live listings per group in the mature window: audio 122, cameras 118, lenses 81, consoles 80, laptops 44, smartphones 38. Minima were 39 in consoles, 4 in phones and 2 in laptops.

**What it means:** all three inputs clear, with one caveat.

Entry price is sound as the overreach input. Repricing fired on a workable minority, moved down only (mechanism confirmed) and moved reluctantly. A 7% trim leaves a seller who stood 30% above their peers still standing high, so the original mistake is not laundered by its own correction.

Live density runs opposite to group count. Consoles is consistently dense, with a mean of 80 and never below 39. That is the clean crowding read the scope decision assumed, now demonstrated rather than asserted. Phones bought breadth by paying in density. Its 42 groups yield the most seller × category cells, but the floor drops to 4 live listings, where a position within the group means close to nothing.

**What this changed:** positional readings in phones need a minimum-density gate. A verdict drawn from a 4-listing group cannot carry the weight of one drawn from a 117-listing group. The threshold is a Phase 3 decision; the need for one is established here.

The two in-scope categories turn out to be complementary rather than redundant. Phones supplies resolution: many cells, some thin. Consoles supplies robustness: fewer cells, all dense. Each covers the other's weakness, which strengthens any comparative claim between them.

Repricing is selected by an age-and-gap rule, so the 3,073 repriced listings are structurally the slow movers, not a random subset. Repricing frequency is therefore not a seller-competence signal, since the rule is uniform across sellers. But the repriced flag is a candidate input to the overreach signature, where "stood high, repriced, still failed" is stronger evidence than price position alone.

**What it left open:** the minimum-density threshold is not set. Whether repriced listings skew toward non-sale exits is a diagnosis-phase question (an outcome slice, not a distribution read); the hypothesis is banked, not tested. The brief's ~50–60 live-per-group expectation is exceeded in four categories and undershot in phones and laptops. The two in-scope categories sit at 38 and 80, on opposite sides of it, so 50–60 should not be treated as a norm.

## 8. Trust leverage: tested in part, deferred

*Scope decision · listings and sellers · phones and consoles*

**Question:** this pass operationalises four seller-value dimensions rather than the full panel. Before accepting that boundary, one dimension left out deserved a check: trust leverage, which asks whether a seller's credibility converts into better outcomes. Losing it means losing a specific and useful diagnosis, "this seller is held back by the certification tier", which is a lever the platform directly controls. It was worth confirming as a real trade rather than assuming it.

**Why we checked before deciding:** in this marketplace buyers never see who they are buying from. A seller's reputation reaches the buyer through two routes only: where the platform ranks their listings, and the Assured/Select badge on the listing. The badge is by far the more directly measurable of the two, so it was the sensible first test of whether a seller's reputation actually determines whether their listings earn Select.

There was also a technical concern to rule out. If reputation and the badge moved together too tightly, we could not tell whether "Select listings sell better" means the badge helps or simply that better sellers hold the badges. Those are two findings requiring two different actions.

**What we did:** sellers active in phones and consoles were sorted by reputation into four equal-sized bands, from the lowest quarter to the highest. The bands used rank rather than fixed rating cutoffs, so they reflect the actual spread rather than an assumed scale. For each seller we measured the share of their listings carrying Select, calculated within each category. Sellers with fewer than ten listings in a category were excluded, since a badge share computed on a handful of listings is noise.

Crucially, we reported the range within each band, not only the average. The question is not whether averages rise but whether reputation explains badge attainment, and that is answered by comparing variation between bands against variation within them.

**What we found:** reputation moves badge attainment, but only slightly. From the lowest-reputation quarter to the highest, the share of listings earning Select rises from about 27% to 41%. That is fourteen points across the entire reputation range, with the top two bands nearly identical (39% and 41%).

The spread inside each band is far larger. Among the highest-reputation console sellers, individual badge rates run from 21% to 90%. Among the lowest-reputation phone sellers, they run from 13% to 52%. Variation within a reputation band is roughly four to five times the variation between bands. Two sellers with near-identical reputations can have completely different badge rates, and poorly rated sellers frequently out-earn well-rated ones.

**What it means:** two conclusions, and one important limit on how far they reach.

The technical concern is resolved. Reputation and the badge are clearly not locked together, so badge effects and seller effects could be separated cleanly. Trust leverage is identifiable and buildable.

The badge itself, however, turns out to be a weak read on the seller. Because within-band variation swamps between-band variation, reputation explains only a small share of who earns Select. Most of it appears to be driven by the listing itself: where the unit was sourced and what condition it arrived in.

The limit is the important part. This tests one of credibility's two channels, not the dimension. Reputation also reaches buyers through platform ranking, which operates earlier in the buying journey and is the broader carrier of the two, and we have measured nothing about that channel. So what is established is narrow and specific: the badge is only loosely tied to the seller. It does not establish that credibility fails to convert into outcomes. That question remains genuinely open. Reading it properly means comparing outcomes for sellers of differing reputation at matched price and matched listing conditions, across the funnel rather than at any single point.

**Decision:** trust leverage is deferred, not discarded, and not disproven. The cheaper and more legible half of the dimension was tested and came back weak. Building the dimension on the remaining channel would require the matched-comparison work described above. That is a substantially heavier and more methodologically delicate construction than this engagement's timeline supports, and one where mis-attribution is a known risk. The defer is therefore on cost and remaining uncertainty, not on a finding that the dimension is thin. Should this analysis be extended, trust leverage remains a live candidate with its identifiability already confirmed, which is itself a useful result to carry forward.

**Scope of this finding:** both measurements cover phones and consoles only, the two categories in immediate scope. Certification standards are deliberately category-dependent: the badge is easier to earn where the platform can verify condition reliably, which describes phones and consoles better than it describes optics or audio. The finding should not be generalised to the other four categories, where the badge's informativeness and credibility's role may differ substantially. Those categories are likewise deferred rather than cut. They are outside BazaarFlow's immediate concern for this pass, not outside the method's reach.

**What this costs, stated plainly:** two diagnoses cannot be issued here. We cannot flag "this seller is gated by certification" as a distinct finding. Nor can we flag sellers whose performance is unstable over time rather than simply weak, which is a separate deferred dimension. Consequently, where the analysis finds no case for supporting a seller, that is reported as "no case found within the instrumented panel" rather than as a final verdict. That keeps "we looked and found nothing" separate from "we did not build the instrument that would have looked".

**What it left open:** whether credibility converts through platform ranking, the untested half of this dimension. Funnel efficiency, which identifies where in the buying journey a seller loses customers rather than only that they do, remains the strongest candidate extension. It was not attempted here because it requires processing the full interaction history at listing grain. Also open: this reading used band extremes rather than a full within-band distribution. That is adequate for a scope decision, but a finding carrying more analytical weight would warrant the tighter measure.

## 9. Do auction lots succeed and fail together?

*Familiarisation · units table · auction lots*

**Question:** auction purchases are made as sealed batches, where a seller bids on a pallet of units without inspecting them. If the units in a batch turn out to share a common condition problem, then a seller's losses arrive in clusters rather than scattered independently across their inventory. That distinction decides whether "this seller buys badly" is a judgment about their skill or a description of their luck, which makes it load-bearing for any sourcing verdict.

**Why this matters before building anything:** suppose batch outcomes were independent, with each unit succeeding or failing on its own. Then a seller buying in volume would see good and bad units average out, and auction would simply become the cheapest reliable channel. Sourcing would stop being a competence and become an obvious arbitrage.

If outcomes cluster, the arithmetic changes completely. A seller who bought four batches of eight units has made four bets, not thirty-two, and no amount of volume diversifies that risk away. Scoring their dead-stock rate as sourcing judgment would then be scoring a dice roll.

**What we did:** two cuts. First, we confirmed that the batch identifier is populated only where it should be, so any clustering found is genuinely about auction purchases and not contamination from another channel. Second, we calculated each batch's failure rate (the share of its units that resolved without selling) and looked at how those rates are distributed across batches. Units still unresolved at the close of the observation window were excluded from the calculation entirely, since not-yet-sold is not the same as failed. Batches with fewer than three resolved units were dropped as too thin to produce a meaningful rate.

**What we found:** batch identifiers are cleanly scoped. They are present on all 4,882 auction units and absent from all 6,960 buyback, 6,899 retail-return, 5,483 trade-in and 3,491 surplus units. There are 608 distinct batches, averaging 8 units each.

Batch failure rates are concentrated at both extremes. 53.6% of batches (260) came through with zero failures. At the other end, 7.8% (38 batches) lost more than three-fifths of their units, and a further 4.9% (24 batches) lost more than four-fifths. The middle bands are comparatively sparse: 14.2%, 10.7% and 8.7% across the 1–20%, 21–40% and 41–60% ranges.

**What it means:** that two-tailed shape is the finding. If units failed independently at the overall rate, nearly every batch of eight would land somewhere near that average. A batch losing seven of its eight units would require seven separate misfortunes in a row and would be almost unheard of. Instead we see 62 batches where the majority of the contents failed, alongside a large population of completely clean batches. Outcomes within a batch clearly move together: a batch tends to come good or come bad as a unit.

Average batch size is flat across every failure band (7.9 to 8.9 units). That rules out the obvious alternative explanation. The disastrous batches are not small ones where a single unit swings the percentage; they are ordinary-sized batches that genuinely went wrong.

**What this changed:** sourcing competence cannot be read from a seller's dead-stock rate alone. It must account for how many batches a seller bought, not how many units. A seller with thirty-two auction units acquired across four batches provides four independent observations, not thirty-two. Treating unit count as sample size would badly overstate confidence in that seller's sourcing verdict, and would penalise a sound buyer who drew two bad pallets. Sellers with high auction volume spread across many batches can be assessed with reasonable confidence; sellers with few batches cannot, regardless of unit count.

This also affects margin assessment. Because failures arrive in clusters traceable to single purchases, a seller's exposure to loss is more volatile than an independent-outcomes view would suggest. For auction-heavy sellers in particular, looking only at units that sold gives an especially distorted picture, since the units that did not sell are concentrated rather than dispersed.

**What it left open:** batch counts per seller, and the threshold at which batch volume becomes sufficient for a confident sourcing verdict, are decisions for the analysis phase rather than readings taken here. Whether failure clustering differs between the two categories in scope has not been examined.

## 10. Revenue efficiency: what capital costs while it waits

*Familiarisation · units, listings and orders · capital residence, sale values and the loss side*

**Question:** revenue efficiency asks how much return a seller generates per unit of capital tied up, over time. Before that can be computed, three inputs need checking. Two of them had never been examined at all: how long capital actually sits in a unit before it resolves, and what units sell for. The third emerged from the second. If sale prices never fall below cost, then losses must be realised somewhere else, and that somewhere had to be found.

**Why these queries:** efficiency is a return measure, not a margin measure, and the difference is entirely the time term. Two sellers with identical margins are not equally valuable to the platform if one turns their stock over four times a year and the other twice. The faster seller generates twice the transaction activity from the same inventory base, and transaction activity is what platform support is ultimately allocated against. That makes holding duration the denominator of the whole dimension, and it had not been looked at.

The known weakness of this measure is that it flatters. A unit that never sells generates no sale record, so a calculation built only on completed sales sees every success and none of the failures. The distortion is worst for sellers who price too ambitiously, since their occasional sales are unusually profitable. Correcting that requires knowing what the failures actually cost, which is why the loss side had to be measured directly rather than assumed.

**What we did:**

- **Holding duration** was measured as the span between acquisition and resolution, split by how the unit ended. Capital burden was expressed as cost multiplied by weeks held, which is the actual denominator term.
- **Unresolved units** at the close of the observation window were excluded rather than counted as instant. Unresolved is unfinished, not fast, and including them would make every seller appear quicker than they are.
- **Sale values** were read at the grain margin will eventually be computed, joined from orders through listings to the originating unit.
- **Recovery** was measured as a fraction of landed cost rather than in rupees, since ₹2,000 recovered is near-total loss on a ₹30,000 unit and a reasonable salvage on a ₹4,000 one.

![capital burden by fate: dead stock costs no more to buy but consumes ~3x the capital-time](../figures/figure_04_capital_weeks_by_fate.png)

![recovery by disposal route: wholesale 50%, parts 31%, recycle 10%, write-off 0%](../figures/figure_05_recovery_by_exit_route.png)

**What we found:**

**Holding duration.** Units that sold resolved in 4.5 weeks on average, ranging from a single day to 129 days. Units that died did not: the fastest took 99 days and the slowest 154, averaging 15.6 weeks. There is a hard floor, because a listing must exhaust its full exposure period before it is withdrawn. Nothing fails quickly.

**Capital burden.** Dead units are marginally cheaper to acquire and prepare than units that sell (₹12,819 against ₹14,662). But they consume roughly three times the capital-time: 199,659 rupee-weeks per unit against 63,732. The entire difference is duration.

**Sale values.** These are plausible against costs in every category, from audio (₹9,755 average sale on ₹4,721 landed cost) to laptops (₹50,954 on ₹23,625). Of 16,762 completed sales, none sold below its landed cost.

**The loss side.** Losses are realised entirely through the disposal route a failed unit takes, and those routes differ sharply in what they return. Wholesale liquidation recovers 50% of landed cost, parts harvest 31%, recycling 10% and write-off nothing. The ranges are tight and do not overlap. Units abandoned before ever being listed recover 11%. But they do so on a landed cost of ₹30,163, more than double any other route, which destroys ₹26,791 per unit.

**What it means:** the capital-burden gap is the important finding, and it is not obvious from cost alone. Dead stock is not expensive to buy; it is expensive to hold. A failed unit ties up ordinary money for three and a half times as long as a successful one and returns a fraction of it. Put concretely, a seller whose stock fails one time in five has roughly 20% of their units consuming over 40% of their capital-time while producing nothing.

This is why a calculation based only on completed sales misleads so badly here. It omits not just the losses but the largest consumers of capital-time in a seller's inventory. It understates the denominator while inflating the numerator, and both errors run in the same flattering direction.

The absence of below-cost sales is a structural fact worth holding on to: pricing has a floor at landed cost, so no sale in this marketplace loses money. Loss-cutting still happens. A seller whose stock will not move lets it age out and disposes of it, but that happens through the disposal route, never through the sale price. The two decisions stay cleanly separated. Pricing behaviour therefore reads as pure positioning intent, and how well a seller disposes of failed stock is measurable as a competence in its own right. On a typical ₹12,700 unit that competence is worth ₹6,363, the difference between liquidating and writing off.

**What this changed:** revenue efficiency must be calculated across every unit a seller acquired, not every unit they sold, with failed units carrying their losses and their full capital burden. Anything else reproduces the flattery described above. Capital burden must be cost multiplied by time held, not cost alone, since duration is where dead stock does its damage.

Abandonment now demands particular care. At 1,086 units destroying ₹26,791 each, it represents roughly ₹29 million of capital lost before those units ever reached a buyer. That is larger than write-off and recycling combined, and the single most destructive fate in the dataset. It is also concentrated in one sourcing channel, where we have already established that abandonment does not behave like a genuine commercial decision ([entry 4](#4-is-buyback-abandonment-real)). That combination means the exclusion placed on that channel's abandonment figures is not a minor caveat. Applied loosely, it would push sellers using that channel to the bottom of the efficiency ranking for reasons that say nothing about how well they operate.

**What it left open:** censored units have accumulated capital-time without a resolution. The cleanest treatment is to exclude them under the same exposure rule used elsewhere, but that should be an explicit choice when the measure is built rather than a default.
