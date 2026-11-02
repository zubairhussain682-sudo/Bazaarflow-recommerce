-- Question:       Does a seller's reputation determine whether their listings earn the Select
--                 badge?
-- Why it matters: If badge and reputation move together, a badge effect and a seller effect
--                 cannot be told apart. If they barely move together, the badge is a weak read
--                 on the seller.
-- Analytical use: Cross-category seller overlap, and Select share by reputation quartile with
--                 the spread inside each band.
-- Journal entry:  "Scope decision: trust leverage partially tested, deferred"
-- SELECT-only. Run against the analysis database.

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
