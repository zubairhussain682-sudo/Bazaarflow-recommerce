-- Question:       Are peer groups populated enough, does the entry price survive repricing, and
--                 how crowded is a group in practice?
-- Why it matters: Position inside a peer group is noise if the group is thin, and overreach is
--                 unreadable if repricing erases the original stand.
-- Analytical use: Peer-group population, entry vs current price divergence, and live density per
--                 group in weeks 30-52.
-- Journal entry:  "Familiarization: positional inputs — peer-group population, price divergence, live density"
-- SELECT-only. Run against the analysis database.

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
