-- Calculations across rows, without collapsing them as GROUP BY does.
SET search_path = shop;

CREATE TEMP VIEW monthly_sales AS
SELECT date_trunc('month', o.order_date)::date AS month, sum(i.quantity * p.price) AS sales
FROM orders o
JOIN order_items i USING (order_id)
JOIN products p USING (product_id)
WHERE o.status = 'delivered'
GROUP BY month;

-- Running total, and change from the month before
SELECT month, sales,
       sum(sales) OVER (ORDER BY month) AS running_total,
       sales - lag(sales) OVER (ORDER BY month) AS change
FROM monthly_sales
ORDER BY month;

-- Each month's share of all sales
SELECT month, round(100 * sales / sum(sales) OVER (), 1) AS percent_of_sales
FROM monthly_sales
ORDER BY month;

-- Rank products by price inside each category
SELECT category, name, price,
       rank() OVER (PARTITION BY category ORDER BY price DESC) AS price_rank
FROM products
ORDER BY category, price_rank;

-- Latest order of each customer: number the rows, then keep the first
SELECT customer_id, order_id, order_date
FROM (
    SELECT *, row_number() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS n
    FROM orders
) AS numbered
WHERE n = 1
ORDER BY customer_id;

-- Days since the same customer's previous order
SELECT customer_id, order_id,
       order_date - lag(order_date) OVER (PARTITION BY customer_id ORDER BY order_date) AS days_since_last
FROM orders
ORDER BY customer_id, order_date;
