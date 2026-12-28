-- When an index helps, checked with EXPLAIN on 200,000 made-up rows.
SET search_path = shop;

CREATE TEMP TABLE visits AS
SELECT n AS visit_id, n % 5000 AS customer_id, date '2024-01-01' + n % 365 AS visit_date
FROM generate_series(1, 200000) AS n;
ANALYZE visits;

-- Without an index, every row is read (Seq Scan)
EXPLAIN (COSTS OFF) SELECT * FROM visits WHERE customer_id = 42;

CREATE INDEX visits_customer ON visits (customer_id);
CREATE INDEX visits_date ON visits (visit_date);
ANALYZE visits;

-- Now only the matching rows are read, through the index
EXPLAIN (COSTS OFF) SELECT * FROM visits WHERE customer_id = 42;

-- Wrapping the column in a function hides it from the index...
EXPLAIN (COSTS OFF) SELECT * FROM visits WHERE to_char(visit_date, 'YYYY-MM-DD') = '2024-03-01';

-- ...comparing the column itself does not
EXPLAIN (COSTS OFF) SELECT * FROM visits WHERE visit_date = '2024-03-01';
