-- Question:       How do units end, and how many are still unresolved when the observation
--                 window closes?
-- Why it matters: An unresolved unit is unfinished, not failed. Counting it as a failure would
--                 punish sellers whose newest stock has not yet had time to sell.
-- Analytical use: Sizes the censored share behind the exposure gate on liquidity contribution.
-- Journal entry:  "Familiarization: units cost distributions and exit-state spread"
-- SELECT-only. Run against the analysis database.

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
