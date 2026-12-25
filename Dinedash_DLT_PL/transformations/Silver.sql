-- SILVER LAYER: Clean + Normalize

CREATE OR REFRESH STREAMING TABLE cleaned_orders (
  CONSTRAINT valid_order_id EXPECT (order_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_customer EXPECT (customer_id IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_items EXPECT (size(items_ordered) > 0) ON VIOLATION DROP ROW
)
AS
SELECT
  order_id, timestamp AS order_ts, customer_id, restaurant_id, agent_id, delivery_location_id, items_ordered,
  explode(items_ordered) AS item, total_amount, tip, payment_method, order_status
FROM STREAM(LIVE.orders_bronze);

CREATE OR REFRESH STREAMING TABLE orders_silver (
  CONSTRAINT valid_restaurant_name EXPECT (restaurant_name IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_agent EXPECT (agent_name IS NOT NULL) ON VIOLATION DROP ROW,
  CONSTRAINT valid_item EXPECT (item_id IS NOT NULL) ON VIOLATION DROP ROW
)
AS
SELECT
  o.order_id, o.order_ts, o.customer_id, c.name AS customer_name, c.email, o.restaurant_id, r.name AS restaurant_name, r.cuisines, r.rating AS restaurant_rating, o.agent_id, a.name AS agent_name, a.rating AS agent_rating, o.delivery_location_id, l.city, o.item.item_id AS item_id, i.item_name, i.category,
  o.item.price AS item_price, o.item.quantity AS item_quantity, o.total_amount, o.tip, o.payment_method,
  o.order_status
FROM STREAM(LIVE.cleaned_orders) o
LEFT JOIN LIVE.customers_bronze c
  ON o.customer_id = c.customer_id
LEFT JOIN LIVE.restaurants_bronze r
  ON o.restaurant_id = r.restaurant_id
LEFT JOIN LIVE.agents_bronze a
  ON o.agent_id = a.agent_id
LEFT JOIN LIVE.items_bronze i
  ON o.item.item_id = i.item_id
LEFT JOIN LIVE.locations_bronze l
  ON o.delivery_location_id = l.location_id;

CREATE OR REFRESH STREAMING TABLE orders_with_agents AS
SELECT
  o.order_id, o.order_ts, o.agent_id, a.name AS agent_name, a.rating AS agent_rating, o.tip
FROM STREAM(LIVE.cleaned_orders) o
LEFT JOIN agents_bronze a
  ON o.agent_id = a.agent_id;


CREATE OR REFRESH STREAMING TABLE orders_with_items AS
SELECT
  o.order_id, o.order_ts, o.restaurant_id, exploded.item_id, i.item_name, i.category, exploded.price, exploded.quantity
FROM (
  SELECT
    order_id,
    timestamp AS order_ts,
    restaurant_id,
    explode(items_ordered) AS exploded
  FROM STREAM(LIVE.orders_bronze)
) o
LEFT JOIN items_bronze i
  ON exploded.item_id = i.item_id;

CREATE OR REFRESH STREAMING TABLE orders_with_locations AS
SELECT
  o.order_id, o.order_ts, o.delivery_location_id, l.city, l.state, l.area
FROM STREAM(LIVE.cleaned_orders) o
LEFT JOIN locations_bronze l
  ON o.delivery_location_id = l.location_id;