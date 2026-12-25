CREATE OR REFRESH STREAMING TABLE orders_bronze AS
SELECT *
FROM STREAM READ_FILES(
  '/Volumes/pattan_fardeen_malik1/default/dinedash/orders/',
  format => 'json'
);

CREATE LIVE TABLE restaurants_bronze AS
SELECT *
FROM READ_FILES(
  '/Volumes/pattan_fardeen_malik1/default/dinedash/dim_restaurants.csv',
  format => 'csv',
  inferSchema => true,
  header => true
);

CREATE LIVE TABLE items_bronze AS
SELECT *
FROM READ_FILES(
  '/Volumes/pattan_fardeen_malik1/default/dinedash/dim_menu_items.csv',
  format => 'csv',
  inferSchema => true,
  header => true
);

CREATE LIVE TABLE customers_bronze AS
SELECT * 
FROM READ_FILES(
  '/Volumes/pattan_fardeen_malik1/default/dinedash/dim_customers.csv',
  format => 'csv',
  inferSchema => true,
  header => true
);

CREATE LIVE TABLE agents_bronze AS
SELECT * 
FROM READ_FILES(
  '/Volumes/pattan_fardeen_malik1/default/dinedash/dim_delivery_agents.csv',
  format => 'csv',
  inferSchema => true,
  header => true
);
CREATE LIVE TABLE locations_bronze AS
SELECT *
FROM READ_FILES(
  '/Volumes/pattan_fardeen_malik1/default/dinedash/dim_locations.csv',
  format => 'csv',
  inferSchema => true,
  header => true
);