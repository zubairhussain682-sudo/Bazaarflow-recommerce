-- 1. Units by source channel, with abandonment rate per channel.
--    Surfaced the anomaly: direct_buyback abandons at 14.45%, ~20x every other channel.
SELECT
    source_channel,
    COUNT(*)                                              AS unit_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)    AS pct_of_total,
    COUNT(DISTINCT seller_id)                             AS n_sellers,
    -- conditional count: abandoned units within each channel (NULL exits stay in denominator, correctly)
    SUM(CASE WHEN exit_type = 'abandoned_pre_listing'
             THEN 1 ELSE 0 END)                           AS n_abandoned,
    ROUND(100.0 * SUM(CASE WHEN exit_type = 'abandoned_pre_listing'
             THEN 1 ELSE 0 END) / COUNT(*), 2)            AS abandon_rate_pct
FROM units
GROUP BY source_channel
ORDER BY unit_count DESC;


-- 2. Channel x fate cost signature.
--    Tests WHY each channel abandons: refurb_to_acq > 1 = killed by repair cost (coherent);
--    << 1 = abandoned on the acquisition axis (buyback's inversion).
SELECT
    source_channel,
    CASE WHEN exit_type = 'abandoned_pre_listing'
         THEN 'abandoned' ELSE 'reached_listing' END      AS fate,
    COUNT(*)                                              AS n_units,
    ROUND(AVG(acquisition_cost), 0)                       AS avg_acq,
    ROUND(AVG(refurb_cost), 0)                            AS avg_refurb,
    ROUND(AVG(refurb_cost) / AVG(acquisition_cost), 2)    AS refurb_to_acq,
    ROUND(AVG(acquisition_cost + refurb_cost), 0)         AS avg_landed,
    ROUND(MIN(refurb_cost), 0)                            AS min_refurb,
    ROUND(MAX(refurb_cost), 0)                            AS max_refurb
FROM units
GROUP BY source_channel, fate
ORDER BY source_channel, fate;


-- 3. Buyback category x fate, against an all-channel category baseline.
--    Simpson's guard: tests whether buyback's high abandoned-acquisition cost is a real
--    within-category effect or just category mix (abandoned units skewing to expensive categories).
SELECT
    category,
    CASE WHEN exit_type = 'abandoned_pre_listing'
         THEN 'abandoned' ELSE 'reached_listing' END      AS fate,
    COUNT(*)                                              AS n_units,
    -- self-annotate reliability: any cell under 20 units is a rumor, not a reading
    CASE WHEN COUNT(*) < 20 THEN 'THIN' ELSE '' END       AS cell_flag,
    ROUND(AVG(acquisition_cost), 0)                       AS avg_acq,
    ROUND(AVG(refurb_cost), 0)                            AS avg_refurb,
    ROUND(AVG(refurb_cost) / AVG(acquisition_cost), 2)    AS refurb_to_acq,
    ROUND(AVG(acquisition_cost + refurb_cost), 0)         AS avg_landed_buyback,
    -- the yardstick: category baseline over ALL units, so each buyback cell reads against "normal for this category"
    cat_ref.cat_avg_acq                                   AS cat_avg_acq_allchan,
    cat_ref.cat_avg_landed                                AS cat_avg_landed_allchan
FROM units u
-- baseline lives in its own scope: outer WHERE filters to buyback, but the reference group
-- must span every channel, so it can't be a window function over the filtered rows
JOIN (
    SELECT
        category,
        ROUND(AVG(acquisition_cost), 0)               AS cat_avg_acq,
        ROUND(AVG(acquisition_cost + refurb_cost), 0)  AS cat_avg_landed
    FROM units
    GROUP BY category
) AS cat_ref USING (category)
WHERE u.source_channel = 'direct_buyback'
-- cat_ref cols in GROUP BY are a syntactic tax (functionally determined by category, grain unchanged)
GROUP BY category, fate, cat_ref.cat_avg_acq, cat_ref.cat_avg_landed
ORDER BY category, fate;


-- Exit-state distribution + censoring count.
-- exit_type IS NULL = unresolved at week 52 = the censored cohort (denominator-honesty
-- fact for liquidity contribution: acquired-but-not-yet-resolved, must not count as failures).
SELECT
    COALESCE(exit_type, 'UNRESOLVED (censored)')          AS exit_state,
    COUNT(*)                                              AS n_units,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)    AS pct_of_total
FROM units
GROUP BY exit_type
ORDER BY n_units DESC;


-- 1. Acquisition timing across the 52-week window.
--    Grain: acquisition WEEK, derived from acquired_date. Population-level — no seller split.
--    Purpose: see the growth curve's shape and size the supply sitting inside the final exposure
--    window, i.e. the units the fully-exposed liquidity gate excludes.
SELECT
    -- DATEDIFF from the earliest acquisition, floored to 7-day ticks, reconstructs the week index
    -- without needing a separate tick column on units.
    FLOOR(DATEDIFF(acquired_date,
                   (SELECT MIN(acquired_date) FROM units)) / 7)   AS acq_week,
    COUNT(*)                                                      AS n_units,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2)            AS pct_of_total,
    -- running share: "what % of all supply had been acquired by end of week N" — this is the
    -- column that sizes the gate (read it at week 39 = 52 minus the exposure window)
    ROUND(100.0 * SUM(COUNT(*)) OVER (ORDER BY FLOOR(DATEDIFF(acquired_date,
                   (SELECT MIN(acquired_date) FROM units)) / 7))
          / SUM(COUNT(*)) OVER (), 1)                             AS cumulative_pct
FROM units
GROUP BY acq_week
ORDER BY acq_week;


-- 2. Empirical exposure window: how long do listings stay live before dying UNSOLD?
--    Grain: one deactivated-because-stale listing. Measures live-duration = deactivated_at - created_at.
--    listings carries no "reason for deactivation" column, so we join to the unit's exit_type to
--    separate "deactivated because it SOLD" (fast, good outcome — must be excluded) from
--    "deactivated because it went STALE" (the thing being measured). Mixing them would drag the
--    window left and understate the exposure a listing actually gets.
SELECT
    FLOOR(DATEDIFF(l.deactivated_at, l.created_at) / 7)   AS live_weeks,
    COUNT(*)                                              AS n_listings,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)    AS pct,
    ROUND(100.0 * SUM(COUNT(*)) OVER (
              ORDER BY FLOOR(DATEDIFF(l.deactivated_at, l.created_at) / 7))
          / SUM(COUNT(*)) OVER (), 1)                     AS cumulative_pct
FROM listings l
JOIN units u ON l.unit_id = u.unit_id
WHERE l.deactivated_at IS NOT NULL           -- only resolved listings (still-live ones have no end date)
  AND u.exit_type IS NOT NULL                -- unit resolved (not censored/in-flight)
  AND u.exit_type <> 'sold'                  -- THE key filter: exclude sale-deaths, keep staleness-deaths
  AND u.exit_type <> 'abandoned_pre_listing' -- abandoned units never listed; guards against a bad join row
GROUP BY live_weeks
ORDER BY live_weeks;


-- 1. Peer-group population: the denominator every positional reading is computed against.
--    WHY: within-group price position is noise if the group is thin. This establishes whether
--    groups are populated enough for position to be a meaningful quantity, and whether some
--    groups are starved while others are fat (which would shape where verdicts can land).
SELECT
    category,
    COUNT(*)                                        AS n_peer_groups,
    SUM(listings_in_group)                          AS total_listings,
    ROUND(AVG(listings_in_group), 0)                AS mean_per_group,
    -- min/max expose spread the mean hides: two categories can share a mean while one is even
    -- and the other has fat groups carrying starved ones
    MIN(listings_in_group)                          AS min_group,
    MAX(listings_in_group)                          AS max_group,
    ROUND(MAX(listings_in_group) / MIN(listings_in_group), 1) AS max_min_ratio
FROM (
    -- inner: one row per peer group with its listing count. Materialized first because the outer
    -- query computes statistics OF those counts (mean/min/max of group sizes) — an aggregate of
    -- an aggregate cannot be done in a single pass.
    SELECT category, peer_group_id, COUNT(*) AS listings_in_group
    FROM listings
    GROUP BY category, peer_group_id
) AS pg
GROUP BY category
ORDER BY n_peer_groups DESC;


-- 2. Entry vs current price divergence: does repricing leave the positioning decision readable?
--    WHY: entry_price is the positioning DECISION (immutable); current_price is that position
--    after the market moved underneath it. Overreach can only be read from entry, because a
--    listing that repriced down looks correctly-positioned at current price — the evidence of
--    the mistake erased by its correction. If repricing were frequent and deep, positioning
--    would be flattened toward reference and the axis would lose its discriminator.
SELECT
    CASE
        WHEN current_price = entry_price THEN 'unchanged'
        WHEN current_price < entry_price THEN 'repriced down'
        ELSE 'repriced up'   -- mechanism should never move prices up; surfaced so a surprise can't hide
    END                                                   AS price_movement,
    COUNT(*)                                              AS n_listings,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)    AS pct_of_listings,
    -- depth normalized to entry price, not rupees: a ₹2k cut is trivial on an ₹80k laptop and
    -- brutal on a ₹6k lens. Normalizing makes moves comparable across the price range.
    ROUND(AVG(100.0 * (entry_price - current_price) / entry_price), 1) AS mean_pct_cut,
    MIN(ROUND(100.0 * (entry_price - current_price) / entry_price, 1)) AS min_pct_cut,
    MAX(ROUND(100.0 * (entry_price - current_price) / entry_price, 1)) AS max_pct_cut
FROM listings
GROUP BY price_movement
ORDER BY n_listings DESC;


-- 3. Live peer-group density in the mature window.
--    WHY: crowding here is purely structural — no weight, no dial — so its strength can only be
--    read from how many LIVE substitutes share a group. Lifetime counts (query 1) overstate this
--    badly, since listings enter and die continuously; a buyer competes against what is live at
--    that moment. Scoped to weeks 30-52 because early ticks are structurally sparse by design
--    (back-loaded growth), so early density is not evidence about crowding.
WITH weeks AS (
    SELECT 30 AS w UNION ALL SELECT 31 UNION ALL SELECT 32 UNION ALL SELECT 33 UNION ALL
    SELECT 34 UNION ALL SELECT 35 UNION ALL SELECT 36 UNION ALL SELECT 37 UNION ALL
    SELECT 38 UNION ALL SELECT 39 UNION ALL SELECT 40 UNION ALL SELECT 41 UNION ALL
    SELECT 42 UNION ALL SELECT 43 UNION ALL SELECT 44 UNION ALL SELECT 45 UNION ALL
    SELECT 46 UNION ALL SELECT 47 UNION ALL SELECT 48 UNION ALL SELECT 49 UNION ALL
    SELECT 50 UNION ALL SELECT 51
),
listing_span AS (
    -- dates converted to week indices on the same origin as acquisition weeks, so the two are
    -- comparable. deactivated_at NULL = never died = still live at window close; encoded as a
    -- sentinel end-week rather than dropped, because "never died" is a fact about liveness.
    SELECT
        category,
        peer_group_id,
        FLOOR(DATEDIFF(created_at, (SELECT MIN(acquired_date) FROM units)) / 7)     AS start_w,
        CASE WHEN deactivated_at IS NULL THEN 999
             ELSE FLOOR(DATEDIFF(deactivated_at, (SELECT MIN(acquired_date) FROM units)) / 7)
        END                                                                         AS end_w
    FROM listings
),
live_counts AS (
    -- interval join: matching on a RANGE, not equality, so each listing produces one row per week
    -- it spans. This is how a table of spans (created -> deactivated) becomes a table of states
    -- at points in time.
    SELECT ls.category, ls.peer_group_id, w.w AS week, COUNT(*) AS live_listings
    FROM listing_span ls
    JOIN weeks w ON w.w >= ls.start_w AND w.w <= ls.end_w
    GROUP BY ls.category, ls.peer_group_id, w.w
)
SELECT
    category,
    ROUND(AVG(live_listings), 0)     AS mean_live_per_group,
    MIN(live_listings)               AS min_live,
    MAX(live_listings)               AS max_live,
    COUNT(DISTINCT peer_group_id)    AS n_groups
FROM live_counts
GROUP BY category
ORDER BY mean_live_per_group DESC;


-- Cross-category seller population: sellers active in BOTH phones and consoles.
-- WHY: a seller's traits pay off differently depending on which category they're standing in,
-- so the cleanest comparison holds the seller constant and lets the category vary. That
-- comparison only exists for sellers present in both, and only where both sides have volume.
SELECT
    COUNT(*)                                              AS n_sellers_in_both,
    ROUND(AVG(phone_units), 0)                            AS mean_phone_units,
    ROUND(AVG(console_units), 0)                          AS mean_console_units,
    -- a seller with 40 phone units and 2 console units cannot support a comparison on the
    -- console side; this counts those with meaningful presence in both
    SUM(CASE WHEN phone_units >= 15 AND console_units >= 15 THEN 1 ELSE 0 END) AS n_usable_both
FROM (
    SELECT
        seller_id,
        SUM(CASE WHEN category = 'smartphones' THEN 1 ELSE 0 END) AS phone_units,
        SUM(CASE WHEN category = 'consoles'    THEN 1 ELSE 0 END) AS console_units
    FROM units
    WHERE category IN ('smartphones', 'consoles')
    GROUP BY seller_id
) AS s
WHERE phone_units > 0 AND console_units > 0;


-- Does seller reputation determine Select-badge attainment?
-- WHY: buyers cannot see sellers here, so reputation reaches them only via platform ranking and
-- the listing badge. If the badge tracks reputation tightly, "Select sells better" and "good
-- sellers sell better" are indistinguishable — different findings, different actions. If it
-- tracks weakly, the badge is a poor instrument for reading a seller's credibility at all.
-- Both questions are answered by the same cut.
WITH seller_trust AS (
    -- rank-based bands rather than fixed rating cutoffs, so the tiers reflect the actual spread
    SELECT seller_id, rating,
           NTILE(4) OVER (ORDER BY rating) AS trust_quartile   -- 1 = lowest, 4 = highest
    FROM sellers
),
seller_cat_badge AS (
    -- grain: seller x category. The badge is awarded per LISTING, so a seller holds a mix of
    -- Assured and Select — that mix is the measurement, and it's why one seller can sit on both
    -- sides of the badge line.
    SELECT
        seller_id,
        category,
        COUNT(*)                                                     AS n_listings,
        ROUND(100.0 * SUM(CASE WHEN assurance_tier = 'Select' THEN 1 ELSE 0 END)
              / COUNT(*), 1)                                         AS pct_select
    FROM listings
    WHERE category IN ('smartphones', 'consoles')
    GROUP BY seller_id, category
    HAVING COUNT(*) >= 10       -- a badge rate computed on a handful of listings is noise;
                                -- filtered at the grain where the ratio is formed
)
SELECT
    scb.category,
    st.trust_quartile,
    COUNT(*)                                       AS n_sellers,
    ROUND(AVG(st.rating), 2)                       AS mean_rating,
    ROUND(AVG(scb.pct_select), 1)                  AS mean_pct_select,
    -- min/max matter more than the average here: they show the spread WITHIN a reputation band,
    -- which is what reveals whether reputation is really doing the work
    ROUND(MIN(scb.pct_select), 1)                  AS min_pct_select,
    ROUND(MAX(scb.pct_select), 1)                  AS max_pct_select
FROM seller_cat_badge scb
JOIN seller_trust st ON st.seller_id = scb.seller_id
GROUP BY scb.category, st.trust_quartile
ORDER BY scb.category, st.trust_quartile;


-- 1. lot_id structure: where it's populated and how lots are sized.
--    WHY: lot_id should exist only for auction purchases (units bought as a sealed batch) and be
--    NULL everywhere else. Confirming that first, because if lot_id leaked into other channels the
--    clustering read below would be measuring something else entirely.
--    Lot SIZE matters on its own: a seller buying 4 lots of 8 units is making four bets, not
--    thirty-two — small-N risk that volume does not diversify away.
SELECT
    source_channel,
    COUNT(*)                                                       AS n_units,
    COUNT(lot_id)                                                  AS n_with_lot_id,  -- COUNT(col) skips NULLs
    COUNT(DISTINCT lot_id)                                         AS n_distinct_lots,
    ROUND(COUNT(lot_id) / NULLIF(COUNT(DISTINCT lot_id), 0), 1)    AS mean_units_per_lot
FROM units
GROUP BY source_channel
ORDER BY n_with_lot_id DESC;


-- 2. THE LOAD-BEARING ONE: do outcomes cluster within lots?
--    WHY: auction lots are bought as sealed batches, so units in a lot may share a common
--    condition problem. If that holds, a seller's dead stock arrives in BATCHES traceable to one
--    bad purchase, not scattered independently across their inventory. That distinction decides
--    whether "buys badly" reads as competence or as variance:
--      - independent outcomes -> a large auction buyer's duds average out, and auction becomes
--        strictly better than other channels at volume (sourcing stops being a skill)
--      - clustered outcomes -> four lots is four bets, and a seller can be sunk by one bad batch
--        despite sound judgement (sourcing skill and sourcing luck must be told apart)
--    Method: for each lot, what share of its units failed to sell? If a shared shock is present,
--    those shares pile up at the EXTREMES (lots that went fine, lots that went bad). Under
--    independence they would bunch near the overall average instead.
SELECT
    CASE
        WHEN pct_dead = 0                      THEN '0% (clean lot)'
        WHEN pct_dead <= 20                     THEN '1-20%'
        WHEN pct_dead <= 40                     THEN '21-40%'
        WHEN pct_dead <= 60                     THEN '41-60%'
        WHEN pct_dead <= 80                     THEN '61-80%'
        ELSE                                         '81-100% (bad lot)'
    END                                                    AS lot_failure_band,
    COUNT(*)                                               AS n_lots,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1)     AS pct_of_lots,
    -- flat mean lot size across bands rules out the alternative explanation that bad lots are
    -- just small lots where one unit swings the percentage
    ROUND(AVG(lot_size), 1)                                AS mean_lot_size
FROM (
    SELECT
        lot_id,
        COUNT(*)                                                          AS lot_size,
        -- "dead" = resolved but never sold. exit_type IS NULL (still in flight at window close)
        -- is EXCLUDED from the numerator AND denominator: unresolved is not failure, it's
        -- censoring — the same discipline applied to the liquidity denominator.
        SUM(CASE WHEN exit_type IS NOT NULL AND exit_type <> 'sold'
                 THEN 1 ELSE 0 END)                                       AS n_dead,
        ROUND(100.0 * SUM(CASE WHEN exit_type IS NOT NULL AND exit_type <> 'sold'
                 THEN 1 ELSE 0 END)
              / NULLIF(SUM(CASE WHEN exit_type IS NOT NULL THEN 1 ELSE 0 END), 0), 1) AS pct_dead
    FROM units
    WHERE lot_id IS NOT NULL
    GROUP BY lot_id
    -- lots with too few resolved units cannot produce a meaningful rate
    HAVING SUM(CASE WHEN exit_type IS NOT NULL THEN 1 ELSE 0 END) >= 3
) AS lot_outcomes
GROUP BY lot_failure_band
ORDER BY MIN(pct_dead);


-- 1. CAPITAL RESIDENCE TIME: how long is money tied up in a unit before it resolves?
--    WHY: this is the DENOMINATOR of revenue efficiency (return per unit of capital-time).
--    Without it, efficiency is a margin measure, not a return measure — and the distinction is
--    the point: two sellers with identical margins are not equally valuable if one turns stock
--    over four times a year and the other twice. In re-commerce holding time is also a margin
--    DRIVER, since a held unit depreciates as reference prices drift.
--    Split by fate because the two should behave very differently — sold units resolve when a
--    buyer appears, failed units resolve only when the exposure period runs out.
--    Censored units (exit_date NULL) are EXCLUDED, not counted as zero-duration: unresolved is
--    not fast, it's unfinished. Including them would make every seller look quicker than they are.
SELECT
    CASE WHEN exit_type = 'sold' THEN 'sold'
         WHEN exit_type = 'abandoned_pre_listing' THEN 'abandoned pre-listing'
         ELSE 'dead stock (other exits)' END                      AS fate,
    COUNT(*)                                                      AS n_units,
    ROUND(AVG(DATEDIFF(exit_date, acquired_date) / 7.0), 1)       AS mean_weeks_held,
    MIN(DATEDIFF(exit_date, acquired_date))                       AS min_days,
    MAX(DATEDIFF(exit_date, acquired_date))                       AS max_days,
    ROUND(AVG(acquisition_cost + refurb_cost), 0)                 AS mean_landed_cost,
    -- the actual denominator term: cost x time. Shown at unit grain so the two fates can be
    -- compared on capital burden rather than on price, which is where they differ.
    ROUND(AVG((acquisition_cost + refurb_cost)
              * DATEDIFF(exit_date, acquired_date) / 7.0), 0)     AS mean_capital_weeks
FROM units
WHERE exit_date IS NOT NULL       -- resolved only; censored units have accrued time but no outcome
GROUP BY fate
ORDER BY n_units DESC;


-- 2. Sale value distribution: the revenue side of the margin calculation.
--    WHY: margin = sale value - landed cost. Both cost columns are verified; sale value is the
--    one input never inspected. A scale check — is revenue plausible against known costs, and
--    does the shape hide a problem (a floor at zero, sales that couldn't cover their own cost)?
--    Joined through listings to units so sale values read against the cost base that produced
--    them, at the grain margin will actually be computed.
SELECT
    u.category,
    COUNT(*)                                                      AS n_sold,
    ROUND(AVG(o.order_value), 0)                                  AS mean_order_value,
    ROUND(AVG(u.acquisition_cost + u.refurb_cost), 0)             AS mean_landed_cost,
    -- category-level scale check, NOT a seller metric and NOT a verdict. Seller-level margin is
    -- analysis-phase work and must be anchored on units ACQUIRED — this cut is survivor-only
    -- by construction and must never travel into a seller reading.
    ROUND(AVG(o.order_value) - AVG(u.acquisition_cost + u.refurb_cost), 0) AS mean_gross_spread,
    -- floor sanity check: how many sales failed to cover their own landed cost
    SUM(CASE WHEN o.order_value < (u.acquisition_cost + u.refurb_cost)
             THEN 1 ELSE 0 END)                                   AS n_sold_below_cost
FROM orders o
JOIN listings l ON o.listing_id = l.listing_id
JOIN units    u ON l.unit_id    = u.unit_id
GROUP BY u.category
ORDER BY n_sold DESC;


-- 3. Recovery relative to landed cost, by exit route: the LOSS side.
--    WHY: query 2 established that sale price never falls below landed cost, so losses are never
--    realised through the sale channel. They are realised entirely through the disposal route a
--    failed unit takes. Recovery value alone doesn't give the loss; recovery as a FRACTION of
--    what the unit cost does — the same normalization logic used for refurb-to-acquisition.
--    Split by exit type because how well a seller disposes of failed stock is a candidate
--    competence, and that only means something if the routes differ in what they return.
SELECT
    exit_type,
    COUNT(*)                                                          AS n_units,
    ROUND(AVG(acquisition_cost + refurb_cost), 0)                     AS mean_landed_cost,
    -- recovery_value = 0 is a GENUINE zero (a write-off recovers nothing by definition), not
    -- missing data. It must enter the average as zero, or the loss is understated.
    ROUND(AVG(recovery_value), 0)                                     AS mean_recovery,
    ROUND(100.0 * AVG(recovery_value)
          / AVG(acquisition_cost + refurb_cost), 1)                   AS recovery_pct_of_landed,
    -- the same fact in rupees: capital destroyed per unit on this route, which is what enters
    -- the efficiency numerator as a negative
    ROUND(AVG(acquisition_cost + refurb_cost) - AVG(recovery_value), 0) AS mean_capital_lost,
    -- spread check: a mean recovery rate is only trustworthy if routes are internally consistent
    ROUND(MIN(100.0 * recovery_value / NULLIF(acquisition_cost + refurb_cost, 0)), 1) AS min_recovery_pct,
    ROUND(MAX(100.0 * recovery_value / NULLIF(acquisition_cost + refurb_cost, 0)), 1) AS max_recovery_pct
FROM units
WHERE exit_type IS NOT NULL
  AND exit_type <> 'sold'          -- sold units return order_value, not recovery_value
  AND recovery_value IS NOT NULL   -- makes the assumption explicit rather than silently dropping
GROUP BY exit_type
ORDER BY recovery_pct_of_landed DESC;
