-- GOLD LAYER: Insightful Metrics

-- 1. Total orders per restaurant
CREATE LIVE TABLE total_orders_per_restaurant AS
SELECT
  restaurant_name,
  COUNT(DISTINCT order_id) AS total_orders
FROM orders_silver
GROUP BY restaurant_name;

-- 2. Top-selling items
CREATE LIVE TABLE top_selling_items AS
SELECT
  item_name,
  SUM(item_quantity) AS total_qty_sold
FROM orders_silver
GROUP BY item_name
ORDER BY total_qty_sold DESC
LIMIT 10;

-- 3. Average delivery fee and tip by city
CREATE LIVE TABLE avg_fees_by_city AS
SELECT
  city,
  AVG(restaurant_rating) AS avg_restaurant_rating,
  AVG(tip) AS avg_tip
FROM orders_silver
GROUP BY city;

-- 4. Agent performance
CREATE LIVE TABLE agent_order_counts AS
SELECT
  agent_name,
  COUNT(DISTINCT order_id) AS orders_handled,
  AVG(agent_rating) AS avg_rating
FROM orders_silver
GROUP BY agent_name
ORDER BY orders_handled DESC;

-- 5. Revenue trend
CREATE LIVE TABLE daily_revenue_trend AS
SELECT
  DATE(order_ts) AS order_date,
  SUM(total_amount) AS total_revenue
FROM LIVE.orders_silver
GROUP BY order_date
ORDER BY order_date;

-- 6. Customer lifetime value
CREATE LIVE TABLE customer_ltv AS
SELECT
  customer_id,
  customer_name,
  SUM(total_amount) AS lifetime_spend
FROM orders_silver
GROUP BY customer_id, customer_name
ORDER BY lifetime_spend DESC;

CREATE OR REFRESH STREAMING TABLE orders_with_customers AS
SELECT
  o.order_id,
  o.customer_id,
  c.name AS customer_name,
  c.location_id AS customer_location_id,
  o.total_amount,
  o.tip,
  o.payment_method,
  o.order_status
FROM STREAM(LIVE.cleaned_orders) o
LEFT JOIN LIVE.customers_bronze c
  ON o.customer_id = c.customer_id;

CREATE LIVE TABLE customer_order_counts AS
SELECT
  customer_name,
  COUNT(*) AS total_orders
FROM orders_with_customers
GROUP BY customer_name;