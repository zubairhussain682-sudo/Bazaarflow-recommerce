-- Familiarization: unit supply distribution across sourcing channels + per-channel abandonment rate
SELECT
    source_channel,
    COUNT(*) AS unit_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_total,
    COUNT(DISTINCT seller_id) AS n_sellers,
    SUM(CASE WHEN exit_type = 'abandoned_pre_listing' THEN 1 ELSE 0 END) AS n_abandoned,
    ROUND(100.0 * SUM(CASE WHEN exit_type = 'abandoned_pre_listing' THEN 1 ELSE 0 END) / COUNT(*), 2) AS abandon_rate_pct
FROM units
GROUP BY source_channel
ORDER BY unit_count DESC;
