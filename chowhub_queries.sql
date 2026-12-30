-- =============================================
-- ChowHub Food Delivery Analysis
-- SQL Analysis (Part A): Questions 1–20
-- Author: Elsa Nartey
-- Database: chowhub (PostgreSQL 18)
-- =============================================

-- Q1: How many rows are in each of the 5 tables?
SELECT 'customers' AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'restaurants', COUNT(*) FROM restaurants
UNION ALL
SELECT 'riders', COUNT(*) FROM riders
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items;

-- Q2: What are the dates of the first and the last order?
SELECT MIN(order_datetime) AS first_order,
       MAX(order_datetime) AS last_order
FROM orders;

-- Q3a: Customers whose city is not exactly Lagos, Abuja, Port Harcourt, Ibadan or Kano
SELECT customer_id, first_name, last_name, city
FROM customers
WHERE city NOT IN ('Lagos', 'Abuja', 'Port Harcourt', 'Ibadan', 'Kano')
   OR city IS NULL
ORDER BY city;

-- Note: All 2,000 customers fail Q3a because customer cities in this dataset
-- are UK cities (e.g. London, Birmingham), not the Nigerian cities in the brief.
-- The lecturer confirmed to proceed with the data as provided.
-- Formatting issues also found: inconsistent capitals (e.g. BIRMINGHAM)
-- and leading/trailing spaces.
-- 22 distinct city values represent only 5 real cities.

-- Q3a (check): every distinct city value and how many customers have it
SELECT '[' || city || ']' AS city_value, COUNT(*) AS customers
FROM customers
GROUP BY city
ORDER BY city;

-- Q3b: How many customers have no gender recorded?
SELECT COUNT(*) AS no_gender
FROM customers
WHERE gender IS NULL
   OR TRIM(gender) = '';

-- Q4: How many orders were Delivered and Cancelled? What % were cancelled?
SELECT order_status,
       COUNT(*) AS orders,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_orders
FROM orders
GROUP BY order_status
ORDER BY orders DESC;

-- Q5: What were ChowHub's total food sales in 2025?
SELECT SUM(oi.quantity * oi.unit_price) AS total_food_sales
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered';

-- Q6: Delivered orders and food sales for each month. Best and worst month?
SELECT TO_CHAR(o.order_datetime, 'YYYY-MM') AS month,
       COUNT(DISTINCT o.order_id) AS delivered_orders,
       SUM(oi.quantity * oi.unit_price) AS food_sales
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY month
ORDER BY month;

-- Q7: What is the average order value (food sales ÷ number of delivered orders)?
SELECT ROUND(SUM(oi.quantity * oi.unit_price)
             / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered';

-- Q8: How many customers are in each city? (city cleaned with INITCAP(TRIM(city)))
SELECT INITCAP(TRIM(city)) AS city,
       COUNT(*) AS customers,
       ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_customers
FROM customers
GROUP BY INITCAP(TRIM(city))
ORDER BY customers DESC;

-- Q9: Delivered orders and food sales for each restaurant city
SELECT INITCAP(TRIM(r.city)) AS restaurant_city,
       COUNT(DISTINCT o.order_id) AS delivered_orders,
       SUM(oi.quantity * oi.unit_price) AS food_sales
FROM orders o
JOIN restaurants r ON r.restaurant_id = o.restaurant_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY INITCAP(TRIM(r.city))
ORDER BY food_sales DESC;

-- Q10: Which 10 restaurants made the most food sales? (name, city, cuisine)
SELECT r.restaurant_name,
       INITCAP(TRIM(r.city)) AS city,
       r.cuisine,
       SUM(oi.quantity * oi.unit_price) AS food_sales
FROM orders o
JOIN restaurants r ON r.restaurant_id = o.restaurant_id
JOIN order_items oi ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY r.restaurant_id, r.restaurant_name, r.city, r.cuisine
ORDER BY food_sales DESC
LIMIT 10;

-- Q11: Food sales and average customer rating for each cuisine
-- (sales are summed per order first, so each rating is counted once)
WITH order_sales AS (
    SELECT o.order_id,
           o.restaurant_id,
           o.customer_rating,
           SUM(oi.quantity * oi.unit_price) AS order_sales
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY o.order_id, o.restaurant_id, o.customer_rating
)
SELECT r.cuisine,
       SUM(os.order_sales) AS food_sales,
       ROUND(AVG(os.customer_rating), 2) AS avg_rating
FROM order_sales os
JOIN restaurants r ON r.restaurant_id = os.restaurant_id
GROUP BY r.cuisine
ORDER BY food_sales DESC;

-- Q12: Which 10 menu items sold the most, by total quantity? (delivered orders only)
SELECT oi.item_name,
       oi.category,
       SUM(oi.quantity) AS total_quantity
FROM order_items oi
JOIN orders o ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY oi.item_name, oi.category
ORDER BY total_quantity DESC
LIMIT 10;

-- Note: payment methods in the data (Card, PayPal, Digital Wallet, Cash on Delivery)
-- differ slightly from the data dictionary (Card, Bank Transfer, Wallet, Cash on Delivery).
-- Q13: For each payment method: total orders, cancelled orders, cancellation rate (%)
SELECT payment_method,
       COUNT(*) AS total_orders,
       SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) AS cancelled_orders,
       ROUND(SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) * 100.0
             / COUNT(*), 2) AS cancellation_rate_pct
FROM orders
GROUP BY payment_method
ORDER BY cancellation_rate_pct DESC;

-- Q14: What is the average delivery time in each restaurant city?
SELECT INITCAP(TRIM(r.city)) AS restaurant_city,
       ROUND(AVG(o.delivery_time_mins), 1) AS avg_delivery_mins
FROM orders o
JOIN restaurants r ON r.restaurant_id = o.restaurant_id
WHERE o.order_status = 'Delivered'
GROUP BY INITCAP(TRIM(r.city))
ORDER BY avg_delivery_mins DESC;

-- Q15: What is the average delivery time for each rider vehicle type?
SELECT INITCAP(TRIM(ri.vehicle_type)) AS vehicle_type,
       COUNT(*) AS delivered_orders,
       ROUND(AVG(o.delivery_time_mins), 1) AS avg_delivery_mins
FROM orders o
JOIN riders ri ON ri.rider_id = o.rider_id
WHERE o.order_status = 'Delivered'
GROUP BY INITCAP(TRIM(ri.vehicle_type))
ORDER BY avg_delivery_mins DESC;

-- Q16: Delivered orders in time bands (under 30, 30-44, 45-59, 60+). Average rating per band?
SELECT CASE
           WHEN delivery_time_mins < 30 THEN '1. Under 30'
           WHEN delivery_time_mins < 45 THEN '2. 30-44'
           WHEN delivery_time_mins < 60 THEN '3. 45-59'
           ELSE '4. 60+'
       END AS delivery_band,
       COUNT(*) AS delivered_orders,
       ROUND(AVG(customer_rating), 2) AS avg_rating
FROM orders
WHERE order_status = 'Delivered'
  AND delivery_time_mins IS NOT NULL
GROUP BY delivery_band
ORDER BY delivery_band;

-- Q17a: Which hour of the day gets the most orders? (all orders placed)
SELECT EXTRACT(HOUR FROM order_datetime) AS order_hour,
       COUNT(*) AS orders
FROM orders
GROUP BY order_hour
ORDER BY orders DESC;

-- Q17b: Which day of the week gets the most orders? (all orders placed)
SELECT TRIM(TO_CHAR(order_datetime, 'Day')) AS day_of_week,
       COUNT(*) AS orders
FROM orders
GROUP BY day_of_week
ORDER BY orders DESC;

-- Q18: Top 5 riders by delivered orders, with average delivery time and rating
SELECT ri.rider_name,
       INITCAP(TRIM(ri.city)) AS city,
       INITCAP(TRIM(ri.vehicle_type)) AS vehicle_type,
       COUNT(*) AS delivered_orders,
       ROUND(AVG(o.delivery_time_mins), 1) AS avg_delivery_mins,
       ROUND(AVG(o.customer_rating), 2) AS avg_rating
FROM orders o
JOIN riders ri ON ri.rider_id = o.rider_id
WHERE o.order_status = 'Delivered'
GROUP BY ri.rider_id, ri.rider_name, ri.city, ri.vehicle_type
ORDER BY delivered_orders DESC
LIMIT 5;

-- Q19 (Stretch): Group customers by orders placed: none, 1, 2-5, 6+
WITH customer_orders AS (
    SELECT c.customer_id,
           COUNT(o.order_id) AS orders_placed
    FROM customers c
    LEFT JOIN orders o ON o.customer_id = c.customer_id
    GROUP BY c.customer_id
)
SELECT CASE
           WHEN orders_placed = 0 THEN '1. None'
           WHEN orders_placed = 1 THEN '2. 1 order'
           WHEN orders_placed BETWEEN 2 AND 5 THEN '3. 2-5 orders'
           ELSE '4. 6+ orders'
       END AS order_group,
       COUNT(*) AS customers
FROM customer_orders
GROUP BY order_group
ORDER BY order_group;

-- Q20 (Stretch): Month-over-month growth (%) in food sales, using a CTE and LAG()
WITH monthly_sales AS (
    SELECT DATE_TRUNC('month', o.order_datetime) AS month_start,
           SUM(oi.quantity * oi.unit_price) AS food_sales
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY month_start
)
SELECT TO_CHAR(month_start, 'YYYY-MM') AS month,
       food_sales,
       LAG(food_sales) OVER (ORDER BY month_start) AS prev_month_sales,
       ROUND((food_sales - LAG(food_sales) OVER (ORDER BY month_start)) * 100.0
             / LAG(food_sales) OVER (ORDER BY month_start), 2) AS mom_growth_pct
FROM monthly_sales
ORDER BY month_start;