-- BazaarFlow-II -> MySQL. Faithful transfer only: no backfill, no imputation,
-- nothing dropped. Run against the target database.
--
-- Two hazards this file exists to handle:
--
-- 1. BLANK IS NOT NULL. LOAD DATA turns an empty CSV field into 0 for a number
--    column and '' for a text column. Six columns below are genuinely nullable,
--    and silently converting them would make unresolved units read as resolved
--    and unexited units read as total capital losses. Every one is routed
--    through a @variable and NULLIF.
--
-- 2. Some numeric fields are written as '2478.0' against INT columns. The
--    '+ 0' forces a clean numeric conversion before CAST, so strict mode does
--    not reject or truncate-with-warning.
--
-- Files are CRLF, so LINES TERMINATED BY '\r\n' is required; without it a
-- stray carriage return rides along on the last column of every row.
--
-- Foreign key checks stay ON throughout: the load order respects them, and
-- letting them run is a free referential-integrity check over the whole set.

SET SESSION sql_mode = 'STRICT_ALL_TABLES';

-- ---------------------------------------------------------------- parents
LOAD DATA LOCAL INFILE 'output/sellers.csv' INTO TABLE sellers
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (seller_id, join_date, rating, verified);

LOAD DATA LOCAL INFILE 'output/buyers.csv' INTO TABLE buyers
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (buyer_id, signup_date, decidedness);

LOAD DATA LOCAL INFILE 'output/models.csv' INTO TABLE models
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (model_id, category, brand, tier, base_reference_price, entry_tick,
   @predecessor_model_id, model_rating)
  SET predecessor_model_id = NULLIF(@predecessor_model_id, '');

-- ------------------------------------------------------------------ units
-- lot_id / exit_type / exit_date / recovery_value are all nullable here.
LOAD DATA LOCAL INFILE 'output/units.csv' INTO TABLE units
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (unit_id, seller_id, category, model_id, variant, acquired_date,
   source_channel, @lot_id, @acquisition_cost, @refurb_cost, condition_grade,
   @exit_type, @exit_date, @recovery_value)
  SET lot_id           = NULLIF(@lot_id, ''),
      acquisition_cost = CAST(@acquisition_cost + 0 AS SIGNED),
      refurb_cost      = CAST(@refurb_cost + 0 AS SIGNED),
      exit_type        = NULLIF(@exit_type, ''),
      exit_date        = NULLIF(@exit_date, ''),
      recovery_value   = CAST(NULLIF(@recovery_value, '') + 0 AS SIGNED);

-- --------------------------------------------------------------- listings
LOAD DATA LOCAL INFILE 'output/listings.csv' INTO TABLE listings
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (listing_id, unit_id, seller_id, category, model_id, peer_group_id,
   entry_price, current_price, created_at, is_live, @deactivated_at,
   assurance_tier, cosmetic_grade, image_count, description_completeness,
   has_brand, condition_listed, size_listed)
  SET deactivated_at = NULLIF(@deactivated_at, '');

-- ----------------------------------------------------- interactions (x4)
-- The four parts are a transport split only; they land in ONE table.
LOAD DATA LOCAL INFILE 'output/interactions_part1.csv' INTO TABLE interactions
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (interaction_id, listing_id, buyer_id, event_type, event_time);

LOAD DATA LOCAL INFILE 'output/interactions_part2.csv' INTO TABLE interactions
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (interaction_id, listing_id, buyer_id, event_type, event_time);

LOAD DATA LOCAL INFILE 'output/interactions_part3.csv' INTO TABLE interactions
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (interaction_id, listing_id, buyer_id, event_type, event_time);

LOAD DATA LOCAL INFILE 'output/interactions_part4.csv' INTO TABLE interactions
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (interaction_id, listing_id, buyer_id, event_type, event_time);

-- ----------------------------------------------- orders, then price_history
-- orders references interactions(interaction_id), so it must follow the four.
LOAD DATA LOCAL INFILE 'output/orders.csv' INTO TABLE orders
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (order_id, listing_id, buyer_id, cart_event_id, order_time, order_value,
   cart_to_order_minutes);

LOAD DATA LOCAL INFILE 'output/price_history.csv' INTO TABLE price_history
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
  LINES TERMINATED BY '\r\n' IGNORE 1 LINES
  (listing_id, tick, price, reason);
