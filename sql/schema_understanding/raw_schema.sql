-- BazaarFlow-II schema (MySQL). Load CSVs, then add constraints.
CREATE TABLE sellers (seller_id VARCHAR(8) PRIMARY KEY, join_date DATE,
  rating DECIMAL(3,2), verified TINYINT);
CREATE TABLE buyers (buyer_id VARCHAR(8) PRIMARY KEY, signup_date DATE,
  decidedness DECIMAL(4,3));
CREATE TABLE models (model_id VARCHAR(8) PRIMARY KEY, category VARCHAR(16),
  brand VARCHAR(16), tier VARCHAR(8), base_reference_price INT, entry_tick INT,
  predecessor_model_id VARCHAR(8) NULL, model_rating DECIMAL(2,1));
CREATE TABLE units (unit_id VARCHAR(10) PRIMARY KEY, seller_id VARCHAR(8),
  category VARCHAR(16), model_id VARCHAR(8), variant VARCHAR(12),
  acquired_date DATE, source_channel VARCHAR(16), lot_id VARCHAR(8) NULL,
  acquisition_cost INT, refurb_cost INT, condition_grade VARCHAR(8),
  exit_type VARCHAR(24) NULL, exit_date DATE NULL, recovery_value INT NULL,
  FOREIGN KEY (seller_id) REFERENCES sellers(seller_id),
  FOREIGN KEY (model_id) REFERENCES models(model_id));
CREATE TABLE listings (listing_id VARCHAR(10) PRIMARY KEY, unit_id VARCHAR(10),
  seller_id VARCHAR(8), category VARCHAR(16), model_id VARCHAR(8),
  peer_group_id VARCHAR(8), entry_price INT, current_price INT,
  created_at DATE, is_live TINYINT, deactivated_at DATE NULL,
  assurance_tier VARCHAR(8), cosmetic_grade VARCHAR(8), image_count INT,
  description_completeness DECIMAL(4,3), has_brand TINYINT,
  condition_listed TINYINT, size_listed TINYINT,
  FOREIGN KEY (unit_id) REFERENCES units(unit_id),
  FOREIGN KEY (seller_id) REFERENCES sellers(seller_id));
CREATE TABLE price_history (listing_id VARCHAR(10), tick INT, price INT,
  reason VARCHAR(8), INDEX idx_ph (listing_id, tick));
CREATE TABLE interactions (interaction_id VARCHAR(10) PRIMARY KEY,
  listing_id VARCHAR(10), buyer_id VARCHAR(8), event_type VARCHAR(8),
  event_time DATETIME,
  INDEX idx_event (event_type, event_time),
  INDEX idx_listing (listing_id),
  FOREIGN KEY (listing_id) REFERENCES listings(listing_id),
  FOREIGN KEY (buyer_id) REFERENCES buyers(buyer_id));
CREATE TABLE orders (order_id VARCHAR(8) PRIMARY KEY, listing_id VARCHAR(10),
  buyer_id VARCHAR(8), cart_event_id VARCHAR(10), order_time DATETIME,
  order_value INT, cart_to_order_minutes DECIMAL(10,1),
  FOREIGN KEY (listing_id) REFERENCES listings(listing_id),
  FOREIGN KEY (buyer_id) REFERENCES buyers(buyer_id),
  FOREIGN KEY (cart_event_id) REFERENCES interactions(interaction_id));
