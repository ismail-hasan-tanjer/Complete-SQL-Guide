# Complete SQL Guide

[![tests](https://github.com/ismail-hasan-tanjer/Complete-SQL-Guide/actions/workflows/tests.yml/badge.svg)](https://github.com/ismail-hasan-tanjer/Complete-SQL-Guide/actions/workflows/tests.yml)

SQL from `SELECT` to window functions, in nine short PostgreSQL scripts on one small shop database. Every script runs as it is, and all of them are run on every push.

## Contents

| File | Topics |
|---|---|
| `01_sample_data.sql` | Tables, keys, checks and the sample data |
| `02_select.sql` | `WHERE`, `ORDER BY`, `NULL`, date ranges, `CASE` |
| `03_group_by.sql` | `GROUP BY`, `HAVING`, `FILTER`, counting with `NULL` |
| `04_joins.sql` | Inner, left, anti and self joins, and the double-counting mistake |
| `05_subqueries_and_ctes.sql` | Subqueries, CTEs, a recursive CTE |
| `06_window_functions.sql` | Running totals, `lag`, `rank`, latest row per group |
| `07_changing_data.sql` | `INSERT`, `UPDATE`, `DELETE`, upsert, transactions, savepoints |
| `08_views_functions_triggers.sql` | Views, functions, triggers |
| `09_indexes.sql` | Indexes and reading `EXPLAIN` |
| `notes/first_notes.sql` | My first notes from 2025, on several databases. For reading, not for running |

## An example

Latest order of each customer, from `06_window_functions.sql`:

```sql
SELECT customer_id, order_id, order_date
FROM (
    SELECT *, row_number() OVER (PARTITION BY customer_id ORDER BY order_date DESC) AS n
    FROM orders
) AS numbered
WHERE n = 1
ORDER BY customer_id;
```

## Run it

You need PostgreSQL 14 or newer. Create an empty database, then run the files in order. The first one creates a schema called `shop`, replacing any schema with that name.

```sh
createdb sql_guide
psql -d sql_guide -f 01_sample_data.sql
psql -d sql_guide -f 02_select.sql
```

In pgAdmin, open a file in the Query Tool and run it.

## SQL on real data

[Late Delivery Analysis](https://github.com/ismail-hasan-tanjer/late-delivery-analysis) uses the same ideas on 99,441 real orders in nine tables.

## License

[MIT](LICENSE)
