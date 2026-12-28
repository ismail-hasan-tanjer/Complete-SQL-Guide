-- INSERT, UPDATE and DELETE, inside a transaction that is undone at the end.
SET search_path = shop;

BEGIN;

INSERT INTO products VALUES (7, 'Chair', 'Furniture', 4500);

-- RETURNING shows what changed
UPDATE products SET price = price * 1.10
WHERE category = 'Paper'
RETURNING name, price;

-- Upsert: update the row if the key already exists
INSERT INTO products VALUES (7, 'Chair', 'Furniture', 4200)
ON CONFLICT (product_id) DO UPDATE SET price = EXCLUDED.price
RETURNING name, price;

-- After a savepoint, one step can be undone without losing the rest
SAVEPOINT before_delete;
DELETE FROM order_items WHERE order_id = 101;
ROLLBACK TO before_delete;
SELECT count(*) AS items_in_order_101 FROM order_items WHERE order_id = 101;

ROLLBACK;

-- Everything above is gone again
SELECT count(*) AS products FROM products;
