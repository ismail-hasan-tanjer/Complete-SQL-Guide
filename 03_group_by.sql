-- Counting and summing by group.
SET search_path = shop;

-- Orders by status
SELECT status, count(*) AS orders
FROM orders
GROUP BY status
ORDER BY orders DESC;

-- Sales by category. WHERE filters rows before grouping.
SELECT p.category, sum(i.quantity) AS units, sum(i.quantity * p.price) AS sales
FROM orders o
JOIN order_items i USING (order_id)
JOIN products p USING (product_id)
WHERE o.status = 'delivered'
GROUP BY p.category
ORDER BY sales DESC;

-- Customers with at least two delivered orders. HAVING filters groups after grouping.
SELECT customer_id, count(*) AS delivered_orders
FROM orders
WHERE status = 'delivered'
GROUP BY customer_id
HAVING count(*) >= 2
ORDER BY delivered_orders DESC, customer_id;

-- FILTER counts two things in one pass
SELECT to_char(order_date, 'YYYY-MM') AS month,
       count(*) AS orders,
       count(*) FILTER (WHERE status = 'cancelled') AS cancelled
FROM orders
GROUP BY month
ORDER BY month;

-- count(*) counts rows, count(column) skips NULLs
SELECT count(*) AS customers, count(referred_by) AS referred
FROM customers;
