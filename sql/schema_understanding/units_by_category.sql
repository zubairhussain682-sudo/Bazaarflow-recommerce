-- Familiarization: unit supply distribution across the six categories + model breadth per category
SELECT
    category,
    COUNT(*) AS unit_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_total,
    COUNT(DISTINCT seller_id) AS n_sellers,
    COUNT(DISTINCT model_id) AS n_models,
    ROUND(COUNT(*) / COUNT(DISTINCT model_id), 0) AS units_per_model
FROM units
GROUP BY category
ORDER BY unit_count DESC;
