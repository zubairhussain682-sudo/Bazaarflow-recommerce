-- Question:       How long is capital tied up per unit, what do units sell for, and where are
--                 losses realised?
-- Why it matters: Revenue efficiency is return per unit of capital-time. Built on completed
--                 sales alone, it misses the units that consume the most capital.
-- Analytical use: Capital residence by fate, sale values against landed cost, and recovery by
--                 disposal route.
-- Journal entry:  "Familiarization: revenue efficiency inputs — capital residence, sale values, and the loss side"
-- SELECT-only. Run against the analysis database.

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
