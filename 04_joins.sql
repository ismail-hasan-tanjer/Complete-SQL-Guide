-- Combining tables.
SET search_path = shop;

-- INNER JOIN: only customers who have an order
SELECT o.order_id, c.name, o.order_date
FROM orders o
JOIN customers c USING (customer_id)
ORDER BY o.order_id;

-- LEFT JOIN: every customer, with 0 for Farhan. count(o.order_id) skips the NULL row; count(*) would say 1.
SELECT c.name, count(o.order_id) AS orders
FROM customers c
LEFT JOIN orders o USING (customer_id)
GROUP BY c.customer_id, c.name
ORDER BY orders DESC, c.name;

-- Anti-join: products that were never ordered
SELECT p.name
FROM products p
WHERE NOT EXISTS (SELECT 1 FROM order_items i WHERE i.product_id = p.product_id);

-- Self-join: who referred whom
SELECT c.name, r.name AS referred_by
FROM customers c
JOIN customers r ON r.customer_id = c.referred_by
ORDER BY c.customer_id;

-- A common mistake: joining to order_items repeats an order once per item,
-- so count(*) counts items. count(DISTINCT ...) counts orders.
SELECT count(*) AS wrong_order_count, count(DISTINCT o.order_id) AS right_order_count
FROM orders o
JOIN order_items i USING (order_id);
