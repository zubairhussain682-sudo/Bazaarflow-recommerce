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
