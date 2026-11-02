-- Post-load verification. Shows numbers; asserts nothing.
-- Expected values are checked against the CSVs by scripts/setup/load_and_verify.py.

SELECT '--- (a) row counts ---' AS section;
SELECT 'sellers' AS table_name, COUNT(*) AS db_rows FROM sellers
UNION ALL SELECT 'buyers',        COUNT(*) FROM buyers
UNION ALL SELECT 'models',        COUNT(*) FROM models
UNION ALL SELECT 'units',         COUNT(*) FROM units
UNION ALL SELECT 'listings',      COUNT(*) FROM listings
UNION ALL SELECT 'interactions',  COUNT(*) FROM interactions
UNION ALL SELECT 'orders',        COUNT(*) FROM orders
UNION ALL SELECT 'price_history', COUNT(*) FROM price_history;

SELECT '--- (b) NULL counts in nullable columns ---' AS section;
SELECT 'units.recovery_value' AS column_name,
       SUM(recovery_value IS NULL) AS nulls FROM units
UNION ALL SELECT 'units.exit_type',    SUM(exit_type IS NULL)    FROM units
UNION ALL SELECT 'units.exit_date',    SUM(exit_date IS NULL)    FROM units
UNION ALL SELECT 'units.lot_id',       SUM(lot_id IS NULL)       FROM units
UNION ALL SELECT 'listings.deactivated_at',
                 SUM(deactivated_at IS NULL) FROM listings
UNION ALL SELECT 'models.predecessor_model_id',
                 SUM(predecessor_model_id IS NULL) FROM models;

-- Counter-check: if a blank silently became '' or 0 instead of NULL, the NULL
-- count above reads 0 while these read non-zero. Both must be 0.
SELECT '--- (b2) empty-string / zero contamination (must all be 0) ---' AS section;
SELECT 'units.exit_type = ""' AS check_name, COUNT(*) AS bad
       FROM units WHERE exit_type = ''
UNION ALL SELECT 'units.lot_id = ""',  COUNT(*) FROM units WHERE lot_id = ''
UNION ALL SELECT 'units.exit_date zero-date', COUNT(*) FROM units
       WHERE CAST(exit_date AS CHAR) IN ('0000-00-00','')
UNION ALL SELECT 'listings.deactivated_at zero-date', COUNT(*) FROM listings
       WHERE CAST(deactivated_at AS CHAR) IN ('0000-00-00','')
UNION ALL SELECT 'models.predecessor_model_id = ""', COUNT(*) FROM models
       WHERE predecessor_model_id = '';

SELECT '--- (c) units vs listings ---' AS section;
SELECT (SELECT COUNT(*) FROM units)    AS units,
       (SELECT COUNT(*) FROM listings) AS listings,
       (SELECT COUNT(*) FROM units) - (SELECT COUNT(*) FROM listings) AS diff;
