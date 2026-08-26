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
