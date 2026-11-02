-- Question:       Do outcomes within an auction lot move together, or resolve unit by unit?
-- Why it matters: If they cluster, a seller's auction risk is counted in lots, not units, and
--                 buying more volume does not diversify it.
-- Analytical use: Confirms lot_id is scoped to auction units, then reads the distribution of
--                 per-lot failure rates.
-- Journal entry:  "Familiarization: auction lot structure and outcome clustering"
-- SELECT-only. Run against the analysis database.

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
