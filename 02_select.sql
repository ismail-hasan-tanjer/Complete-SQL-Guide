-- Choosing, filtering and sorting rows.
SET search_path = shop;

-- Products under 1,000, cheapest first
SELECT name, price
FROM products
WHERE price < 1000
ORDER BY price;

-- Customers in Dhaka or Sylhet whose name contains "a", in any case
SELECT name, city
FROM customers
WHERE city IN ('Dhaka', 'Sylhet') AND name ILIKE '%a%'
ORDER BY name;

-- NULL needs IS NULL: "referred_by = NULL" is never true
SELECT name
FROM customers
WHERE referred_by IS NULL
ORDER BY name;

-- A half-open date range covers all of February, whatever its length
SELECT order_id, order_date
FROM orders
WHERE order_date >= '2025-02-01' AND order_date < '2025-03-01'
ORDER BY order_date;

-- CASE turns numbers into groups
SELECT name,
       CASE WHEN price >= 5000 THEN 'high'
            WHEN price >= 500  THEN 'medium'
            ELSE 'low' END AS price_group
FROM products
ORDER BY price DESC;
