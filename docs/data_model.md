# Data model and measurement guardrails

Eight tables follow a unit of stock from the moment a seller acquires it to the moment it leaves their hands — sold, salvaged or written off — and every buyer interaction along the way. Most of the distinctions below exist because the obvious join runs perfectly well and still gives a plausible, wrong answer.

```mermaid
flowchart LR
    S[sellers] --> U[units: one acquired item of stock]
    M[models] --> U
    U --> L[listings: the unit offered for sale]
    L --> P[price_history: every price the listing carried]
    L --> I[interactions: view, click, wishlist, cart]
    B[buyers] --> I
    I --> O[orders: a completed purchase]
    B --> O
```

| Table | Grain | Rows | Analytical consequence |
| --- | --- | ---: | --- |
| `sellers` | Seller | 350 | Rating, verification and join date are context, not performance |
| `buyers` | Buyer | 10,000 | Buyers act on listings; they never see which seller is behind one |
| `models` | Product model | 49 | Sets the competitive context a unit is priced and sold within |
| `units` | One acquired item of stock | 27,715 | The denominator for anything a seller *chose to buy* |
| `listings` | One unit offered for sale | 24,369 | Not every unit becomes a listing; a listing is never a unit |
| `price_history` | Listing × price change | 29,388 | The record of every price a listing carried, oldest first |
| `interactions` | One buyer event on one listing | 1,826,568 | Event counts are attention, not sales |
| `orders` | One completed purchase | 16,762 | A sale, tied back to the cart event that preceded it |

## A unit is not a listing

**Question:** is a seller's stock the same thing as what they put up for sale?

**Why it matters:** if it were, sell-through could be read straight off the listings table. It cannot, because some of what a seller buys never reaches a buyer at all — and those are precisely the units that say most about how well they buy.

**Evidence:** there are 27,715 units and 24,369 listings. Every listing belongs to exactly one unit, and no unit was ever listed twice. The 3,346 units without a listing split into two very different groups: **1,086 abandoned before listing** — bought, judged not worth bringing to market, and disposed of — and **2,260 acquired but not yet listed** when observation closed.

**Interpretation:** the first group is a sourcing outcome, and an expensive one. The second is not an outcome at all; those units simply had not had their turn.

**What this changed:** any rate about what a seller does with their stock is anchored on **units**, not listings. Anchor on listings and every abandoned unit — capital lost before a buyer ever saw it — silently disappears from the seller's record.

## A listing carries two prices

**Question:** what price did the seller choose?

**Why it matters:** a seller's pricing is one of the decisions this analysis exists to judge. If repricing overwrote the original price, a seller who stood far too high and was later pulled down would look as if they had priced sensibly all along.

**Evidence:** every listing keeps an **`entry_price`**, set when it was created and never changed, beside a **`current_price`**, which moves when the listing is repriced. `price_history` records each step: 24,369 entry rows, one per listing, and 5,019 reprice rows across the 3,073 listings that were ever repriced.

**Interpretation:** the entry price is the positioning decision. The current price is that decision after the market moved underneath it. They answer different questions, and both are kept.

**What this changed:** positioning and overreach are always read from `entry_price`. See [positioning](measurement_methodology.md#positioning-where-a-seller-chose-to-stand).

## Blank is not zero

**Question:** when a field is empty, what does it mean?

**Why it matters:** several columns are legitimately empty for some rows, and each emptiness means something specific. Read a blank as zero, or drop it, and a real fact turns into a false one.

**Evidence:**

| Column | Empty means | Rows |
| --- | --- | ---: |
| `units.exit_type`, `units.exit_date` | The unit had not resolved when observation closed — 3,972 still live on a listing, 2,260 not yet listed | 6,232 |
| `units.recovery_value` | No recovery applies — the unit sold, or has not exited | 22,994 |
| `units.lot_id` | The unit was not bought as part of an auction lot | 22,833 |
| `listings.deactivated_at` | The listing was still live when observation closed | 3,972 |
| `models.predecessor_model_id` | The model did not replace an earlier one | 45 |

A recovery of zero is a different fact from no recovery: **776 write-offs** carry a genuine `recovery_value` of 0, because a write-off returns nothing by definition.

**Interpretation:** an unresolved unit is unfinished, not failed. A write-off zero is a real loss. A blank recovery is not a loss at all.

**What this changed:** the loaders preserve every blank as `NULL` and check the counts above after loading ([`load.sql`](../scripts/setup/load.sql), [`verify.sql`](../scripts/setup/verify.sql)). Each query states its own treatment of `NULL` rather than relying on a global filter. See [resolution and censoring](measurement_methodology.md#resolution-when-has-a-units-story-ended).

## Who competes with whom: peer groups

**Question:** which listings is a buyer actually choosing between?

**Why it matters:** price only means something against the alternatives on offer. A ₹30,000 phone is cheap in one neighbourhood and absurd in another, so comparing a seller against the whole category would mostly measure which models they stock.

**Evidence:** every listing carries a **`peer_group_id`** — the set of listings a buyer treats as comparable. There are 86 groups: 42 in smartphones, 21 in laptops, 8 in consoles and 5 each in cameras, lenses and audio, built on 49 models (21, 7, 6, 5, 5 and 5).

**Interpretation:** the peer group, not the category, is the competitive neighbourhood. How crowded it is, and where a listing stands inside it, are the facts positioning depends on.

**What this changed:** price position is measured relative to the peer group, and every positional reading is gated on how many live listings that group actually held ([`positional_inputs.sql`](../sql/data_audit/positional_inputs.sql)).

## How a sale is recorded

**Question:** what does the path from a buyer noticing a listing to buying it look like in the data?

**Why it matters:** where a listing loses buyers tells a different story depending on the stage — unseen, seen and passed over, or considered and abandoned at the last step.

**Evidence:** buyer events are stored at listing grain as `view` (1,419,429), `click` (298,153), `wishlist` (65,856) and `cart` (43,130). Wishlisting is optional. A cart is not: every one of the 16,762 orders points back to the cart event that preceded it, records the value paid, and has exactly one listing. No listing sold twice, and every sold unit has exactly one order.

**Interpretation:** the funnel is observable stage by stage, which is what would let a seller's lost buyers be located rather than just counted.

**What this changed:** nothing in this pass reads the funnel directly — funnel efficiency is deferred — but order values feed revenue efficiency through `orders → listings → units`, at the grain margin is computed.

## Sellers and buyers

Sellers carry a **rating** (2.5 to 4.92), a **verified** flag (147 of 350) and a **join date**. Fifty-two sellers joined before the observation period opens — the earliest in January 2023 — so for them, how long they have been operating and how much of that history is visible here are not the same thing. The other 298 joined during the year, and the latest arrivals have had very little time to show anything at all.

Buyers carry a signup date and a `decidedness` score. Crucially, **buyers never see who they are buying from**. A seller's reputation can reach a buyer only through where the platform ranks their listings and through the listing's badge — **Assured** (17,652 listings) or **Select** (6,717). That is why reputation is treated as context to be tested, never as a measure of quality in itself.

## Time

Acquisitions run from 2025-01-05 to 2026-01-03: fifty-two weeks. Week indices throughout are counted from the first acquisition, so that acquisition, listing and exit weeks share one origin and can be compared directly.

Supply is not constant across that year. It builds steadily, which means the final weeks hold far more units than the first — and far more units that have not had time to resolve. The [measurement methodology](measurement_methodology.md#liquidity-contribution-a-completion-rate-anchored-on-acquisition) sets out how that is handled.

Four models enter the catalogue partway through the year — in weeks 18, 24, 32 and 38 — each recorded as succeeding an earlier model through `predecessor_model_id`. The model it succeeds does not disappear: each predecessor kept being listed and kept selling after its successor arrived, between 134 and 271 sales apiece. For a seller stocking that predecessor, the competitive ground shifted mid-year, and a reading that ignores the arrival date would blame the seller for it.

## Inspectable schema

Table definitions, keys and indexes are in [`raw_schema.sql`](../sql/schema_understanding/raw_schema.sql). The first 200 rows of every table are in [`data/samples`](../data/samples).
