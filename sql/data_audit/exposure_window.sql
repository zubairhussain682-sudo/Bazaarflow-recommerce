-- Question:       How much supply arrives late, and how long does a listing stay live before it
--                 dies unsold?
-- Why it matters: Liquidity contribution is a completion rate, so the cut-off for fully-exposed
--                 units has to be exact, and its cost known.
-- Analytical use: Acquisition-week distribution with cumulative share, and live duration of
--                 unsold deaths, which together fix the week-39 cut-off.
-- Journal entry:  "Familiarization: the censoring correction — sized and bounded"
-- SELECT-only. Run against the analysis database.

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
