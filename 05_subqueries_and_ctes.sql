-- Building a query in steps.
SET search_path = shop;

-- Subquery: products priced above the average
SELECT name, price
FROM products
WHERE price > (SELECT avg(price) FROM products)
ORDER BY price DESC;

-- CTE: value of each delivered order, then the customers' totals
WITH order_value AS (
    SELECT o.order_id, o.customer_id, sum(i.quantity * p.price) AS value
    FROM orders o
    JOIN order_items i USING (order_id)
    JOIN products p USING (product_id)
    WHERE o.status = 'delivered'
    GROUP BY o.order_id
)
SELECT c.name, count(*) AS orders, sum(v.value) AS total, round(avg(v.value), 2) AS average_order
FROM order_value v
JOIN customers c USING (customer_id)
GROUP BY c.customer_id, c.name
ORDER BY total DESC;

-- Recursive CTE: everyone who came through Rahim, directly or not
WITH RECURSIVE chain AS (
    SELECT customer_id, name, 0 AS step
    FROM customers
    WHERE name = 'Rahim'
    UNION ALL
    SELECT c.customer_id, c.name, chain.step + 1
    FROM customers c
    JOIN chain ON c.referred_by = chain.customer_id
)
SELECT name, step
FROM chain
ORDER BY step, name;
