-- Storing logic in the database.
SET search_path = shop;

-- A view is a saved query. It does not store rows or make the query faster.
CREATE OR REPLACE VIEW order_totals AS
SELECT o.order_id, o.customer_id, o.status, sum(i.quantity * p.price) AS total
FROM orders o
JOIN order_items i USING (order_id)
JOIN products p USING (product_id)
GROUP BY o.order_id;

SELECT * FROM order_totals ORDER BY total DESC LIMIT 3;

-- A function: total spent by one customer
CREATE OR REPLACE FUNCTION customer_spend(id integer) RETURNS numeric
LANGUAGE sql STABLE AS $$
    SELECT coalesce(sum(total), 0) FROM shop.order_totals
    WHERE customer_id = id AND status = 'delivered';
$$;

SELECT name, customer_spend(customer_id) AS spent
FROM customers
ORDER BY spent DESC, name;

-- A trigger: keep a history of price changes
CREATE TABLE IF NOT EXISTS price_history (
    product_id integer, old_price numeric, new_price numeric, changed_at timestamptz DEFAULT now()
);

CREATE OR REPLACE FUNCTION log_price() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    INSERT INTO shop.price_history (product_id, old_price, new_price)
    VALUES (OLD.product_id, OLD.price, NEW.price);
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER price_changed
AFTER UPDATE ON products
FOR EACH ROW WHEN (OLD.price IS DISTINCT FROM NEW.price)
EXECUTE FUNCTION log_price();

BEGIN;
UPDATE products SET price = 650 WHERE name = 'Mouse';
SELECT product_id, old_price, new_price FROM price_history;
ROLLBACK;
