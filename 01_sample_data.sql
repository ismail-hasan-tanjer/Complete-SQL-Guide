-- A small shop: 6 customers, 6 products, 10 orders. Run this file first.
-- It drops and rebuilds the "shop" schema, so it can be run again at any time.
DROP SCHEMA IF EXISTS shop CASCADE;
CREATE SCHEMA shop;
SET search_path = shop;

CREATE TABLE customers (
    customer_id integer PRIMARY KEY,
    name        text NOT NULL,
    city        text NOT NULL,
    referred_by integer REFERENCES customers
);

CREATE TABLE products (
    product_id integer PRIMARY KEY,
    name       text NOT NULL,
    category   text NOT NULL,
    price      numeric(10, 2) NOT NULL CHECK (price > 0)
);

CREATE TABLE orders (
    order_id    integer PRIMARY KEY,
    customer_id integer NOT NULL REFERENCES customers,
    order_date  date NOT NULL,
    status      text NOT NULL CHECK (status IN ('delivered', 'cancelled'))
);

CREATE TABLE order_items (
    order_id   integer REFERENCES orders,
    product_id integer REFERENCES products,
    quantity   integer NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customers VALUES
    (1, 'Rahim',  'Dhaka',      NULL),
    (2, 'Karim',  'Chattogram', 1),
    (3, 'Salma',  'Dhaka',      1),
    (4, 'Jamal',  'Sylhet',     2),
    (5, 'Nadia',  'Khulna',     4),
    (6, 'Farhan', 'Dhaka',      NULL);   -- never orders

INSERT INTO products VALUES
    (1, 'Keyboard', 'Computer', 1200),
    (2, 'Mouse',    'Computer',  600),
    (3, 'Monitor',  'Computer', 15000),
    (4, 'Notebook', 'Paper',     80),
    (5, 'Pen',      'Paper',     15),
    (6, 'Desk',     'Furniture', 9000);  -- never sold

INSERT INTO orders VALUES
    (101, 1, '2025-01-05', 'delivered'),
    (102, 2, '2025-01-17', 'delivered'),
    (103, 1, '2025-02-02', 'delivered'),
    (104, 3, '2025-02-14', 'cancelled'),
    (105, 3, '2025-02-20', 'delivered'),
    (106, 4, '2025-03-03', 'delivered'),
    (107, 1, '2025-03-11', 'delivered'),
    (108, 2, '2025-03-25', 'delivered'),
    (109, 5, '2025-04-08', 'delivered'),
    (110, 3, '2025-04-19', 'delivered');

INSERT INTO order_items VALUES
    (101, 1, 1), (101, 2, 1),
    (102, 4, 10), (102, 5, 20),
    (103, 3, 1),
    (104, 1, 2),
    (105, 2, 2), (105, 4, 5),
    (106, 3, 1), (106, 1, 1),
    (107, 5, 10),
    (108, 1, 1),
    (109, 4, 20),
    (110, 3, 2);
