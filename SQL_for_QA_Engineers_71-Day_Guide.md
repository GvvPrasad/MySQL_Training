# SQL for QA Engineers: A 71-Day Guide

This guide takes you from never having written a query to using SQL as a QA engineer does every day: checking that data is correct, that the application and the database agree, that tests can fail when they should, and that bugs come with query evidence. You study one concept per day, about 45 to 60 minutes. Every day tells you what to type, run and check.

## Read this first

**What this version is**

This is the general SQL course rebuilt around the QA engineer role. The first six modules teach the SQL a tester needs to read, filter, join and summarize data. Module 7 covers changing data safely, which for a tester means creating test data, using transactions to undo changes, and verifying procedures and triggers. Modules 8 and 9 are the applied QA material: performance basics, schema review, API-versus-database checks, injection testing, data audits, reconciliation and a full test suite.

**What was removed, and why**

| Removed | Reason |
| --- | --- |
| Running totals, moving averages and window frames | Analytics and reporting technique. Testers rank, deduplicate and compare neighbouring rows (kept), but rarely build cumulative trend reports. |
| ROLLUP, GROUPING and unpivoting | Subtotal formatting for business reports. A tester verifies totals with plain GROUP BY and EXCEPT, which are kept. |
| Capstone: store performance report | A business-reporting exercise. Replaced by the QA capstones (verify the rental workflow, build a 30-test suite, defect injection). |
| Pivot matrices with totals and percentages | Presentation work. The pivot idea stays in the conditional aggregation day, and percentage and rate checks stay in their own day. |
| Scorecards and customer tiers | Manager-style reporting. The integrity scorecard for test results is kept in Module 9. |

**What was added**

| Added | Why a QA engineer needs it |
| --- | --- |
| Day 44: Test data management, seeding, masking and cleanup | Every test needs known data that can be created, anonymised and removed repeatably. |
| Day 49: Validating API and UI results against the database | The most common daily use of SQL in QA: does the response match what is stored. |
| Day 50: SQL injection, what a tester checks in the database layer | Security basics every functional tester can check, using parameterised queries and hostile inputs. |

**What was kept and why it matters to QA**

- Foundations, filtering, NULL and data types (Days 1 to 8): most data defects live in NULLs, wrong types and boundary values.
- Aggregation, CASE and conditional aggregation (Days 9 to 13): defect counters and pass/fail summaries.
- Joins, anti-joins and set operations (Days 14 to 20): orphan checks, missing-row checks and source-to-target reconciliation with EXCEPT.
- Subqueries and CTEs, including recursive CTEs (Days 21 to 26): layered verification, and generating bulk or calendar test data.
- String, regular expression, date and conversion functions (Days 27 to 30): format validation, boundary dates and rounding bugs.
- Window functions for ranking, duplicates and gaps (Days 31 to 34): keep-or-delete previews and sequence checks.
- Transactions, isolation, views, procedures and triggers (Days 39 to 43): rolling back test changes, concurrency defects and verifying database logic.
- Indexes, EXPLAIN, normalization and JSON (Days 45 to 48): performance testing basics, schema review and checking stored JSON.
- Applied data testing (Days 53 to 71): audits, validation, reconciliation, sandboxes, mutation testing, test catalogs, capstones and interview practice.

**Assumptions**

- Database engine: MySQL, because the source relies on MySQL features. Use MySQL 8.0.31 or newer (or 8.4). INTERSECT and EXCEPT need 8.0.31.
- Practice data: the Sakila sample database (a fictional DVD rental business), which the source also uses.
- Tool: MySQL Workbench or the mysql command-line client.

**Setup (do this once, before Day 1)**

1. Install MySQL Server 8.x and MySQL Workbench.
2. Download the Sakila sample database from the official MySQL documentation site (it is a zip with sakila-schema.sql and sakila-data.sql).
3. In Workbench, open and run sakila-schema.sql, then sakila-data.sql.
4. Run this and confirm you see a list of tables:

```sql
USE sakila;
SHOW TABLES;
```

**How each day works**

1. **Concept description**: what it is, why it matters, where it fits.
2. **How we will learn it**: the steps for the day.
3. **Practice questions**: ordered from easy to hard. Try each one yourself and write down a prediction before you run it.
4. **Answers**: solution queries at the end of each day. Many questions have more than one correct query, so compare your result with the answer's result, not the exact text.

**Ground rules**

- Type queries yourself rather than pasting them. Typing is how syntax sticks.
- Sakila's data is from 2005 to 2006. When a question needs 'today', use '2005-08-01'.
- Through Day 34 you only read data. From Day 35 you change data, and only in copies whose names start with qa\_. Never modify the original Sakila tables.
- Words are defined the first time they appear. A **query** is one request you send to the database. A **clause** is one part of a query (such as FROM). A **result set** is the table of rows a query returns.

**Sakila map (keep this open)**

| Table | Important columns |
| --- | --- |
| actor | actor\_id, first\_name, last\_name |
| film | film\_id, title, release\_year, language\_id, rental\_duration, rental\_rate, length, replacement\_cost, rating, special\_features |
| film\_actor | actor\_id, film\_id (links actors and films) |
| category, film\_category | category\_id, name; film\_id, category\_id |
| language | language\_id, name |
| inventory | inventory\_id, film\_id, store\_id (one row per physical copy) |
| customer | customer\_id, store\_id, first\_name, last\_name, email, address\_id, active, create\_date |
| rental | rental\_id, rental\_date, inventory\_id, customer\_id, return\_date, staff\_id |
| payment | payment\_id, customer\_id, staff\_id, rental\_id, amount, payment\_date |
| staff, store | staff\_id, store\_id, manager\_staff\_id, address\_id |
| address, city, country | address\_id, address, address2, postal\_code, phone, city\_id; city\_id, city, country\_id; country\_id, country |

**Course map**

- Module 1, Foundations: Days 1 to 8
- Module 2, Summarizing data: Days 9 to 13
- Module 3, Combining tables: Days 14 to 20
- Module 4, Subqueries and CTEs: Days 21 to 26
- Module 5, Functions for real data: Days 27 to 30
- Module 6, Window functions for ranking and sequence checks: Days 31 to 34
- Module 7, Changing data safely, test data, routines and triggers: Days 35 to 44
- Module 8, Performance, design, APIs and security: Days 45 to 52
- Module 9, Applied data testing and verification: Days 53 to 71
- Appendix A, practice method, interview explanations and free resources

---

## Module 1: Foundations

### Day 1: Databases, tables, rows, columns and keys

**Concept description**

A **database** is an organized collection of data. In a **relational database**, data lives in **tables**. A table is a grid: each **row** is one record (one customer, one film) and each **column** is one attribute with a name and a type (first\_name, rental\_rate). **SQL** (Structured Query Language) is the language you use to ask a database questions and to change its data. A **primary key** is a column (or set of columns) whose value uniquely identifies each row and is never empty. A **foreign key** is a column whose values must match the primary key of another table; this is how tables are linked. Everything else in this course builds on understanding tables and keys.

**How we will learn it**

1. Run `SELECT VERSION();` to confirm your MySQL version.
2. Run `USE sakila;` then `SHOW FULL TABLES;`. This lists every table and view.
3. Run `DESCRIBE film;`. Read the Field, Type, Null, Key and Default columns.
4. Run `SHOW CREATE TABLE payment;` and find the lines starting with FOREIGN KEY.
5. Trace the chain customer, rental, inventory, film on paper and name the linking column at each step.

**Practice questions**

1. (Easy) Which MySQL version are you running?
2. (Easy) List every table and view in sakila.
3. (Easy) In DESCRIBE film, which column is the primary key, and which columns allow NULL (empty values)?
4. (Medium) From SHOW CREATE TABLE payment, name each foreign key, the table it points to, and its ON DELETE and ON UPDATE rules.
5. (Medium) Using information\_schema.KEY\_COLUMN\_USAGE, list every foreign key in sakila as table, column, referenced table.
6. (Medium) On paper, draw customer, rental, inventory, film. Which column links each step?
7. (Easy) Record these row counts as your baseline: actor, film, customer, rental, payment, inventory. (Use `SELECT COUNT(*) FROM tablename;`. You will study COUNT on Day 9; for now just copy the pattern.)

**Answers**

```sql
-- 1
SELECT VERSION();
-- 2
SHOW FULL TABLES;
-- 3  Key = PRI on film_id. NULL allowed: description, release_year,
--    original_language_id, length, rating, special_features.
DESCRIBE film;
-- 4  fk_payment_customer (customer, RESTRICT / CASCADE),
--    fk_payment_staff (staff, RESTRICT / CASCADE),
--    fk_payment_rental (rental, SET NULL / CASCADE)
SHOW CREATE TABLE payment;
-- 5
SELECT table_name, column_name, referenced_table_name
FROM information_schema.KEY_COLUMN_USAGE
WHERE table_schema = 'sakila' AND referenced_table_name IS NOT NULL;
-- 6  customer.customer_id = rental.customer_id
--    rental.inventory_id   = inventory.inventory_id
--    inventory.film_id     = film.film_id
-- 7  Expected: actor 200, film 1000, customer 599, rental 16044,
--    payment 16049, inventory 4581
SELECT COUNT(*) FROM actor;
```

---

### Day 2: SELECT and FROM, aliases and DISTINCT

**Concept description**

A **SELECT statement** asks the database to return data. The **SELECT clause** lists the columns you want and the **FROM clause** names the table. `SELECT *` means all columns. An **alias** (`AS name`) gives a column a temporary friendlier name in the output. An **expression** is a calculation, such as `rental_rate * 2`. **DISTINCT** removes duplicate rows from the result. Every later day adds clauses to this basic shape.

**How we will learn it**

1. Type `SELECT * FROM actor LIMIT 10;` (LIMIT caps the number of rows; you learn it fully on Day 6).
2. Pick only the columns you need: `SELECT first_name, last_name FROM actor;`.
3. Add an alias and an expression: `SELECT title, rental_rate * 2 AS double_rate FROM film;`.
4. Add DISTINCT: `SELECT DISTINCT rating FROM film;`.
5. Remember: keywords are not case-sensitive, text values go in single quotes, and a semicolon ends the statement.

**Practice questions**

1. (Easy) Show all columns for the first 10 rows of actor.
2. (Easy) Show title, rental\_rate and length for the first 10 films.
3. (Easy) Show every staff member's first\_name, last\_name and store\_id.
4. (Easy) Show each film's title and a column called new\_cost equal to replacement\_cost plus 10 percent.
5. (Medium) List the distinct ratings used in film.
6. (Medium) List the distinct (rating, rental\_duration) combinations in film.

**Answers**

```sql
-- 1
SELECT * FROM actor LIMIT 10;
-- 2
SELECT title, rental_rate, length FROM film LIMIT 10;
-- 3
SELECT first_name, last_name, store_id FROM staff;
-- 4
SELECT title, replacement_cost * 1.10 AS new_cost FROM film;
-- 5  five values: G, PG, PG-13, R, NC-17
SELECT DISTINCT rating FROM film;
-- 6
SELECT DISTINCT rating, rental_duration FROM film;
```

---

### Day 3: Data types

**Concept description**

Every column has a **data type** that controls what it can store. The ones you meet most: **INT** (whole numbers), **VARCHAR(n)** (text up to n characters), **DECIMAL(p,s)** (exact numbers with p digits in total, s after the decimal point; use it for money), **FLOAT/DOUBLE** (approximate numbers), **DATE** (a calendar date), **DATETIME** and **TIMESTAMP** (date plus time), **ENUM** (one value from a fixed list) and **SET** (zero or more values from a fixed list). DATETIME stores the value exactly as given; TIMESTAMP is stored in UTC and shown in the session's time zone. Knowing types prevents wrong comparisons and rounding bugs later.

**How we will learn it**

1. Run `DESCRIBE payment;`, `DESCRIBE rental;` and `DESCRIBE film;` and read the Type column.
2. Note how literals are written: numbers bare (`4.99`), text and dates quoted (`'PG'`, `'2005-08-01'`).
3. Query information\_schema.COLUMNS to search column types across the whole database.
4. Think about which type you would pick for a price, a birthday and a yes/no flag.

**Practice questions**

1. (Easy) What is the type of payment.amount, rental.rental\_date and film.rating?
2. (Easy) Which film columns are ENUM and which are SET?
3. (Medium) List every column in sakila whose type is DECIMAL or ENUM.
4. (Medium) payment.amount is DECIMAL(5,2). What is the largest value it can hold?
5. (Medium) Why is DECIMAL used for money instead of FLOAT?
6. (Medium) Name one Sakila column of type DATETIME and one of type TIMESTAMP.

**Answers**

```sql
-- 1  DECIMAL(5,2), DATETIME, ENUM('G','PG','PG-13','R','NC-17')
DESCRIBE payment;
-- 2  ENUM: rating.  SET: special_features.
DESCRIBE film;
-- 3
SELECT table_name, column_name, data_type
FROM information_schema.COLUMNS
WHERE table_schema = 'sakila' AND data_type IN ('decimal', 'enum');
-- 4  999.99 (5 digits in total, 2 after the point)
-- 5  DECIMAL is exact. FLOAT stores binary approximations, so sums can drift
--    by tiny amounts (Day 30 demonstrates this).
-- 6  DATETIME: rental.rental_date. TIMESTAMP: last_update on most tables.
```

---

### Day 4: WHERE, comparisons and AND / OR / NOT

**Concept description**

The **WHERE clause** keeps only the rows that satisfy a condition, so you can ask for a subset instead of the whole table. Comparison operators are `=`, `<>` (also `!=`), `<`, `>`, `<=` and `>=`. You combine conditions with **AND** (both true), **OR** (either true) and **NOT** (reverse). Precedence matters: NOT is applied first, then AND, then OR. Use parentheses to make your intent explicit. Text comparison in MySQL is normally **case-insensitive** (set by the column's *collation*, the rule for comparing text); `BINARY` forces a case-sensitive comparison.

**How we will learn it**

1. Start simple: `SELECT title, rental_rate FROM film WHERE rental_rate > 2.99;`.
2. Add a second condition with AND, then swap it for OR and compare the row counts shown by your client.
3. Write `WHERE rating = 'G' OR rating = 'PG' AND rental_rate = 0.99` and then the same with parentheses. Explain the difference.
4. Compare `first_name = 'mary'` with `BINARY first_name = 'mary'`.

**Practice questions**

1. (Easy) Show title and rental\_rate for films that cost more than 2.99 to rent.
2. (Easy) Show first\_name, last\_name and email of every active customer (active = 1).
3. (Easy) Show films released in 2006.
4. (Medium) Show films rated 'PG' or 'PG-13' whose rental\_duration is greater than 5.
5. (Medium) Compare the row counts of `rating = 'G' OR rating = 'PG' AND rental_rate = 0.99` and `(rating = 'G' OR rating = 'PG') AND rental_rate = 0.99`. Why do they differ?
6. (Medium) Does `WHERE first_name = 'mary'` return the same rows as `'MARY'`? Prove it, then prove the case-sensitive difference with BINARY.

**Answers**

```sql
-- 1
SELECT title, rental_rate FROM film WHERE rental_rate > 2.99;
-- 2
SELECT first_name, last_name, email FROM customer WHERE active = 1;
-- 3
SELECT title FROM film WHERE release_year = 2006;
-- 4
SELECT title, rating, rental_duration FROM film
WHERE (rating = 'PG' OR rating = 'PG-13') AND rental_duration > 5;
-- 5  AND binds first, so the first form means: all G films, plus PG films at 0.99.
--    The second form means: G or PG films, but only at 0.99. Fewer rows.
SELECT title FROM film WHERE rating = 'G' OR rating = 'PG' AND rental_rate = 0.99;
SELECT title FROM film WHERE (rating = 'G' OR rating = 'PG') AND rental_rate = 0.99;
-- 6  The default collation ignores case, so both spellings return the same row.
SELECT * FROM customer WHERE first_name = 'mary';
SELECT * FROM customer WHERE first_name = 'MARY';
SELECT * FROM customer WHERE BINARY first_name = 'mary';   -- 0 rows
SELECT * FROM customer WHERE BINARY first_name = 'MARY';   -- 1 row
```

---

### Day 5: IN, BETWEEN and LIKE

**Concept description**

Three shortcuts make filters shorter and clearer. **IN** tests membership in a list. **BETWEEN a AND b** tests a range and is **inclusive** of both ends. **LIKE** matches text patterns: `%` stands for any number of characters (including none) and `_` stands for exactly one character. Each can be reversed with NOT. A classic trap: a date column that also holds a time. `BETWEEN '2005-06-01' AND '2005-06-30'` stops at midnight at the start of June 30 and misses the rest of that day. The safe pattern is a **half-open range**: on or after the start, strictly before the next period's start.

**How we will learn it**

1. Rewrite a chain of ORs as IN: `WHERE rating IN ('G', 'PG')`.
2. Test BETWEEN's boundaries by sorting to see that the endpoints appear.
3. Try patterns: `LIKE 'ZO%'` (starts with), `LIKE '%LOVE%'` (contains), `LIKE '_____'` (exactly five characters).
4. Select a whole month with `>= '2005-06-01' AND < '2005-07-01'`.

**Practice questions**

1. (Easy) Show films rated PG, G or NC-17, using IN.
2. (Easy) Show films with length between 90 and 120, and prove that 90 and 120 are included.
3. (Easy) Show films whose title contains LOVE anywhere.
4. (Medium) Show titles that start with ZO, and titles that are exactly five characters long.
5. (Medium) Show customers whose email ends with @sakilacustomer.org.
6. (Hard) Show rentals from June 2005. Explain why BETWEEN '2005-06-01' AND '2005-06-30' can miss rows, and rewrite it safely.

**Answers**

```sql
-- 1
SELECT title, rating FROM film WHERE rating IN ('PG', 'G', 'NC-17');
-- 2  sort by length: the first row is 90 and the last is 120
SELECT title, length FROM film WHERE length BETWEEN 90 AND 120 ORDER BY length;
-- 3
SELECT title FROM film WHERE title LIKE '%LOVE%';
-- 4
SELECT title FROM film WHERE title LIKE 'ZO%';
SELECT title FROM film WHERE title LIKE '_____';
-- 5
SELECT email FROM customer WHERE email LIKE '%@sakilacustomer.org';
-- 6  '2005-06-30' means 2005-06-30 00:00:00, so rentals later that day are lost.
SELECT rental_id, rental_date FROM rental
WHERE rental_date >= '2005-06-01' AND rental_date < '2005-07-01';
```

---

### Day 6: ORDER BY, LIMIT and OFFSET

**Concept description**

A database makes no promise about row order unless you ask for it. **ORDER BY** sorts the result: ASC (smallest first, the default) or DESC (largest first), and you can sort by several columns, where later columns break ties in earlier ones. **LIMIT n** returns at most n rows; **OFFSET m** skips the first m rows. Together they give you **pagination** (page p with s rows per page uses `LIMIT s OFFSET (p-1)*s`). Pagination only works reliably if the sort is **deterministic**, which means no two rows can tie on the sort key. Adding a unique column (like the primary key) as a final sort column fixes ties.

**How we will learn it**

1. Sort: `SELECT title, length FROM film ORDER BY length DESC;`.
2. Add LIMIT 10 to get the top 10.
3. Sort by two columns, one ascending and one descending.
4. Build page 3 of 20 rows with LIMIT and OFFSET, then add a tiebreaker.

**Practice questions**

1. (Easy) Show the 10 longest films with title and length.
2. (Easy) Show films with replacement\_cost of 20.99 or more, highest cost first.
3. (Medium) Show the first 15 customers sorted by last\_name ascending, then first\_name descending.
4. (Medium) Show the 10 most recent rentals.
5. (Medium) Show page 3 of films sorted by title, 20 per page. What goes wrong if titles tie, and how do you fix it?
6. (Medium) Show PG films longer than 120 minutes, shortest first.

**Answers**

```sql
-- 1
SELECT title, length FROM film ORDER BY length DESC LIMIT 10;
-- 2
SELECT title, replacement_cost FROM film
WHERE replacement_cost >= 20.99 ORDER BY replacement_cost DESC;
-- 3
SELECT last_name, first_name FROM customer
ORDER BY last_name ASC, first_name DESC LIMIT 15;
-- 4
SELECT rental_id, rental_date FROM rental ORDER BY rental_date DESC LIMIT 10;
-- 5  Tied rows may appear in a different order each time, so rows can repeat
--    or vanish across pages. film_id makes the order unique.
SELECT film_id, title FROM film ORDER BY title, film_id LIMIT 20 OFFSET 40;
-- 6
SELECT title, length FROM film
WHERE rating = 'PG' AND length > 120 ORDER BY length;
```

---

### Day 7: NULL, the absence of a value

**Concept description**

**NULL** means unknown or missing. It is not zero and not an empty string. Any comparison with NULL, including `NULL = NULL`, produces NULL (unknown), and WHERE keeps only rows where the condition is true. That is why you test with **IS NULL** and **IS NOT NULL**, never `= NULL`. Useful tools: **COALESCE(a, b, ...)** returns the first non-NULL value; **IFNULL(a, b)** is the two-argument version; **NULLIF(a, b)** returns NULL when a equals b (handy to avoid dividing by zero); `<=>` is a NULL-safe equals. In MySQL, NULLs sort first in ascending order. The **NOT IN trap**: `x NOT IN (1, 2, NULL)` is never true, which silently empties your result.

**How we will learn it**

1. Run `SELECT NULL = NULL, NULL <=> NULL, NULL IS NULL;` and predict first.
2. Find unreturned rentals with `return_date IS NULL`, then try `= NULL` and see nothing.
3. Replace NULLs for display with COALESCE.
4. Run `SELECT 5 NOT IN (1, 2, NULL);` and explain the result.

**Practice questions**

1. (Easy) List rentals that have not been returned, and show why `return_date = NULL` returns nothing.
2. (Easy) Predict then run: `SELECT NULL = NULL, NULL <=> NULL, NULL IS NULL;`
3. (Medium) Predict then run: `SELECT 5 NOT IN (1, 2, NULL);` and explain it.
4. (Medium) Show rental\_id and return\_date, displaying NOT RETURNED when the date is NULL.
5. (Medium) In address, find rows where address2 is NULL and rows where it is an empty string. Why might an application treat them differently?
6. (Medium) Sort rentals by return\_date ascending. Where do NULLs appear, and how do you push them to the end?
7. (Hard) Compute replacement\_cost / NULLIF(length, 0). What is NULLIF protecting against?

**Answers**

```sql
-- 1  = NULL is never true, so it returns no rows
SELECT rental_id FROM rental WHERE return_date IS NULL;
SELECT rental_id FROM rental WHERE return_date = NULL;
-- 2  result: NULL, 1, 1
SELECT NULL = NULL, NULL <=> NULL, NULL IS NULL;
-- 3  result: NULL. 5 <> NULL is unknown, so NOT IN can never be true.
--    A NOT IN subquery that returns any NULL empties your result (Day 21).
SELECT 5 NOT IN (1, 2, NULL);
-- 4
SELECT rental_id, COALESCE(CAST(return_date AS CHAR), 'NOT RETURNED') AS returned_on
FROM rental;
-- 5  NULL means no second line was recorded; '' means someone entered blank text.
--    Run both; your copy may contain only one kind.
SELECT address_id FROM address WHERE address2 IS NULL;
SELECT address_id FROM address WHERE address2 = '';
-- 6  NULLs come first when ascending. To put them last:
SELECT rental_id, return_date FROM rental
ORDER BY return_date IS NULL, return_date;
-- 7  Division by zero. NULLIF turns a zero length into NULL, so the result
--    is NULL instead of an error or warning.
SELECT title, replacement_cost / NULLIF(length, 0) AS cost_per_minute FROM film;
```

---

### Day 8: Checkpoint 1, Foundations

**Concept description**

No new concepts today. You combine everything from Days 1 to 7: choosing columns, filtering, patterns, sorting and NULL. A checkpoint shows what has really stuck. Spend about 10 minutes per problem; whichever one takes noticeably longer is your signal to revisit that day before moving on.

**How we will learn it**

1. Do each problem without looking at the answers. Write the query, predict roughly how many rows you expect, then run it.
2. Check the answers only after you have a working query of your own.
3. Note any problem that took over 10 minutes and re-read the matching day.

**Practice questions**

1. (Easy) Show the first 10 films rated R that are 100 minutes or shorter and do not cost 0.99 to rent, sorted by title.
2. (Easy) Show 20 customers of store 1 whose last name starts with S and who have an email, sorted by last\_name then first\_name.
3. (Medium) Show rentals from July 2005 that have not been returned.
4. (Medium) Show the distinct rental\_duration values among films whose title contains AND, in ascending order.
5. (Medium) Show the 3 most expensive PG-13 films to replace, breaking ties by title.
6. (Hard) Show the 10 most recent payments from July 2005 with an amount from 5.00 to 8.00 inclusive: payment\_id, customer\_id, amount, payment\_date.

**Answers**

```sql
-- 1
SELECT title FROM film
WHERE rating = 'R' AND length <= 100 AND rental_rate <> 0.99
ORDER BY title LIMIT 10;
-- 2
SELECT first_name, last_name, email FROM customer
WHERE store_id = 1 AND last_name LIKE 'S%' AND email IS NOT NULL
ORDER BY last_name, first_name LIMIT 20;
-- 3
SELECT rental_id, rental_date FROM rental
WHERE rental_date >= '2005-07-01' AND rental_date < '2005-08-01'
  AND return_date IS NULL;
-- 4
SELECT DISTINCT rental_duration FROM film
WHERE title LIKE '%AND%' ORDER BY rental_duration;
-- 5
SELECT title, replacement_cost FROM film
WHERE rating = 'PG-13'
ORDER BY replacement_cost DESC, title LIMIT 3;
-- 6
SELECT payment_id, customer_id, amount, payment_date FROM payment
WHERE amount BETWEEN 5.00 AND 8.00
  AND payment_date >= '2005-07-01' AND payment_date < '2005-08-01'
ORDER BY payment_date DESC, payment_id DESC LIMIT 10;
```

---

## Module 2: Summarizing data

### Day 9: Aggregate functions

**Concept description**

So far every query returned individual rows. An **aggregate function** collapses many rows into one value. **COUNT(\*)** counts rows. **COUNT(column)** counts rows where that column is not NULL. **COUNT(DISTINCT column)** counts unique non-NULL values. **SUM**, **AVG**, **MIN** and **MAX** do what their names say and ignore NULLs. Without GROUP BY (Day 10), the whole table is treated as one group, so you get a single result row. Reports, audits and reconciliations are all built from these functions.

**How we will learn it**

1. Run `SELECT COUNT(*) FROM film;`.
2. Combine several aggregates in one SELECT.
3. On rental, run COUNT(\*), COUNT(return\_date) and COUNT(DISTINCT customer\_id) together. Predict which two numbers differ and why.
4. Add a WHERE clause: WHERE filters rows first, then the aggregate is computed.

**Practice questions**

1. (Easy) How many films and how many customers are there?
2. (Easy) What are the average rental\_rate and average length of all films?
3. (Easy) What are the smallest and largest replacement\_cost?
4. (Medium) From rental, run COUNT(\*), COUNT(return\_date) and COUNT(DISTINCT customer\_id) in one query. Explain each number.
5. (Medium) Show the number of payments, the total amount and the average amount.
6. (Medium) How many rentals were made in July 2005, and how many of those are still unreturned?

**Answers**

```sql
-- 1  1000 films, 599 customers
SELECT COUNT(*) AS films FROM film;
SELECT COUNT(*) AS customers FROM customer;
-- 2
SELECT AVG(rental_rate) AS avg_rate, AVG(length) AS avg_length FROM film;
-- 3
SELECT MIN(replacement_cost), MAX(replacement_cost) FROM film;
-- 4  16044 rentals, 15861 with a return date (NULLs are skipped), 599 customers.
--    The gap between the first two is the number of unreturned rentals.
SELECT COUNT(*) AS all_rentals, COUNT(return_date) AS returned,
       COUNT(DISTINCT customer_id) AS customers
FROM rental;
-- 5
SELECT COUNT(*), SUM(amount), AVG(amount) FROM payment;
-- 6
SELECT COUNT(*) AS july_rentals, COUNT(*) - COUNT(return_date) AS unreturned
FROM rental
WHERE rental_date >= '2005-07-01' AND rental_date < '2005-08-01';
```

---

### Day 10: GROUP BY

**Concept description**

**GROUP BY** splits rows into groups that share the same value(s) and produces one output row per group, so aggregates are calculated per group instead of for the whole table. Every column in SELECT must either appear in GROUP BY or be inside an aggregate function; MySQL enforces this with the **ONLY\_FULL\_GROUP\_BY** mode, because otherwise the displayed value would be arbitrary. **GROUP\_CONCAT** joins the values of a group into one text cell. Clause order is fixed: SELECT, FROM, WHERE, GROUP BY, ORDER BY, LIMIT.

**How we will learn it**

1. Run `SELECT rating, COUNT(*) FROM film GROUP BY rating;`.
2. Group by two columns and see one row per combination.
3. Use `GROUP_CONCAT(DISTINCT rental_rate)` to collect values per group.
4. Break the rule on purpose to read the ONLY\_FULL\_GROUP\_BY error.

**Practice questions**

1. (Easy) How many films exist per rating?
2. (Easy) Show the minimum, maximum and average length per rating.
3. (Medium) Show the number of payments, total amount and average amount per staff\_id.
4. (Medium) Show rentals per year and month, oldest first.
5. (Medium) For each rating, list the distinct rental\_rate values in one cell.
6. (Medium) Count customers per store, split by active and inactive.
7. (Hard) Run `SELECT @@sql_mode;`, then write a query that selects a non-grouped column and read the error.

**Answers**

```sql
-- 1
SELECT rating, COUNT(*) AS films FROM film GROUP BY rating;
-- 2
SELECT rating, MIN(length), MAX(length), AVG(length) FROM film GROUP BY rating;
-- 3
SELECT staff_id, COUNT(*) AS payments, SUM(amount) AS total, AVG(amount) AS average
FROM payment GROUP BY staff_id;
-- 4
SELECT YEAR(rental_date) AS yr, MONTH(rental_date) AS mo, COUNT(*) AS rentals
FROM rental GROUP BY yr, mo ORDER BY yr, mo;
-- 5
SELECT rating, GROUP_CONCAT(DISTINCT rental_rate ORDER BY rental_rate) AS rates
FROM film GROUP BY rating;
-- 6
SELECT store_id, active, COUNT(*) AS customers
FROM customer GROUP BY store_id, active;
-- 7  sql_mode contains ONLY_FULL_GROUP_BY. This fails with error 1055:
SELECT rating, title, COUNT(*) FROM film GROUP BY rating;
-- Fix: add title to GROUP BY, or remove it from SELECT.
```

---

### Day 11: HAVING, filtering groups

**Concept description**

**WHERE** filters individual rows before grouping. **HAVING** filters groups after aggregation. You cannot put an aggregate such as `COUNT(*)` in WHERE, because the groups do not exist yet when WHERE runs. The logical order of work is: FROM, WHERE, GROUP BY, HAVING, SELECT, ORDER BY, LIMIT. Keep this order in your head; it explains many later errors. HAVING with `COUNT(*) > 1` is also the standard way to find duplicates.

**How we will learn it**

1. Group films by rental\_duration and keep only groups with more than 15 films.
2. Write a query that needs both: a WHERE condition on rows and a HAVING condition on a total.
3. Use GROUP BY plus HAVING COUNT(\*) > 1 to hunt for duplicates.

**Practice questions**

1. (Easy) Show rental\_duration values used by more than 15 films.
2. (Easy) Show customers with more than 40 rentals.
3. (Medium) Show customers whose payments larger than 5.00 add up to more than 100. Which filter belongs in WHERE and which in HAVING?
4. (Medium) Are there duplicate (first\_name, last\_name) pairs in actor? Duplicate film titles? Duplicate customer emails?
5. (Hard) Show revenue per month from payment. Add the monthly figures by hand and compare them with the overall total. This is a mini reconciliation.

**Answers**

```sql
-- 1
SELECT rental_duration, COUNT(*) AS films FROM film
GROUP BY rental_duration HAVING COUNT(*) > 15;
-- 2
SELECT customer_id, COUNT(*) AS rentals FROM rental
GROUP BY customer_id HAVING COUNT(*) > 40;
-- 3  amount > 5.00 filters rows (WHERE); SUM > 100 filters groups (HAVING)
SELECT customer_id, SUM(amount) AS total FROM payment
WHERE amount > 5.00 GROUP BY customer_id HAVING SUM(amount) > 100;
-- 4  actors: yes, a few pairs. Titles and emails: none.
SELECT first_name, last_name, COUNT(*) AS copies FROM actor
GROUP BY first_name, last_name HAVING COUNT(*) > 1;
SELECT title, COUNT(*) FROM film GROUP BY title HAVING COUNT(*) > 1;
SELECT email, COUNT(*) FROM customer GROUP BY email HAVING COUNT(*) > 1;
-- 5  the months must add up to the SUM(amount) from the second query
SELECT YEAR(payment_date) AS yr, MONTH(payment_date) AS mo, SUM(amount) AS revenue
FROM payment GROUP BY yr, mo ORDER BY yr, mo;
SELECT SUM(amount) FROM payment;
```

---

### Day 12: CASE expressions

**Concept description**

**CASE** is SQL's if/else. A **searched CASE** tests conditions in order and returns the value for the first one that is true: `CASE WHEN cond THEN value ... ELSE value END`. A **simple CASE** compares one expression to several values: `CASE col WHEN 'a' THEN ... END`. With no ELSE, unmatched rows give NULL. CASE can appear in SELECT (to label or bucket values), in ORDER BY (custom sort order) and, as you will see tomorrow, inside aggregates.

**How we will learn it**

1. Bucket film length into labels with a searched CASE.
2. Re-write one label using a simple CASE on rating.
3. Use CASE inside ORDER BY to put one value first.
4. Group by the label you created.

**Practice questions**

1. (Easy) Label each film Short (under 60), Medium (60 to 120) or Long (over 120).
2. (Easy) Label each payment Small (under 2), Medium (2 to 5) or Large (over 5).
3. (Medium) Show each film's rating with a plain-English audience using a simple CASE.
4. (Medium) Show each rental as Open or Returned.
5. (Medium) Sort films so NC-17 comes first, then everything else by rating then title.
6. (Medium) Count films in each length label from question 1.

**Answers**

```sql
-- 1
SELECT title, length,
  CASE WHEN length < 60 THEN 'Short'
       WHEN length <= 120 THEN 'Medium'
       ELSE 'Long' END AS length_label
FROM film;
-- 2
SELECT payment_id, amount,
  CASE WHEN amount < 2 THEN 'Small' WHEN amount <= 5 THEN 'Medium' ELSE 'Large' END AS size
FROM payment;
-- 3
SELECT title, rating,
  CASE rating WHEN 'G' THEN 'Everyone' WHEN 'PG' THEN 'Parental guidance'
              WHEN 'PG-13' THEN 'Teens' WHEN 'R' THEN 'Restricted'
              ELSE 'Adults only' END AS audience
FROM film;
-- 4
SELECT rental_id, CASE WHEN return_date IS NULL THEN 'Open' ELSE 'Returned' END AS status
FROM rental;
-- 5
SELECT title, rating FROM film
ORDER BY CASE WHEN rating = 'NC-17' THEN 0 ELSE 1 END, rating, title;
-- 6
SELECT CASE WHEN length < 60 THEN 'Short' WHEN length <= 120 THEN 'Medium' ELSE 'Long' END AS length_label,
       COUNT(*) AS films
FROM film GROUP BY length_label;
```

---

### Day 13: Conditional aggregation (pivoting rows into columns)

**Concept description**

Put CASE inside an aggregate and you can count or add up only the rows that match a condition, side by side in one row. `SUM(CASE WHEN cond THEN 1 ELSE 0 END)` counts matches; `COUNT(CASE WHEN cond THEN 1 END)` does the same because COUNT ignores NULLs. This technique is called **pivoting**: turning values that were in rows into separate columns. MySQL has no PIVOT keyword, so this is the real technique. The reverse operation, unpivoting, turns columns back into rows with one SELECT per column joined by UNION ALL.

**How we will learn it**

1. Count films priced under 1, from 1 to 3, and over 3 in a single row.
2. Add GROUP BY so you get that row once per rating.
3. Add a Total column and check it against the row count.

**Practice questions**

1. (Easy) In one query, count films with rental\_rate under 1, from 1 to 3, and over 3.
2. (Medium) Per staff\_id, show how many rentals are outstanding and how many returned.
3. (Medium) Show film counts per rating as a single row with one column per rating.
4. (Medium) For each rating, show the three length buckets (under 60, 60 to 120, over 120) as three columns.
5. (Medium) For the first 10 customers, show rentals made in June, July and August 2005 as three columns.
6. (Hard) Add a Total column to question 3 and confirm it equals the number of films.

**Answers**

```sql
-- 1  the three numbers must add up to 1000
SELECT SUM(CASE WHEN rental_rate < 1 THEN 1 ELSE 0 END) AS under_1,
       SUM(CASE WHEN rental_rate BETWEEN 1 AND 3 THEN 1 ELSE 0 END) AS from_1_to_3,
       SUM(CASE WHEN rental_rate > 3 THEN 1 ELSE 0 END) AS over_3
FROM film;
-- 2
SELECT staff_id,
       COUNT(CASE WHEN return_date IS NULL THEN 1 END) AS outstanding,
       COUNT(return_date) AS returned
FROM rental GROUP BY staff_id;
-- 3 and 6
SELECT SUM(rating = 'G') AS g, SUM(rating = 'PG') AS pg, SUM(rating = 'PG-13') AS pg13,
       SUM(rating = 'R') AS r, SUM(rating = 'NC-17') AS nc17, COUNT(*) AS total
FROM film;
-- 4
SELECT rating,
       SUM(length < 60) AS short_films,
       SUM(length BETWEEN 60 AND 120) AS medium_films,
       SUM(length > 120) AS long_films
FROM film GROUP BY rating;
-- 5
SELECT customer_id,
  SUM(rental_date >= '2005-06-01' AND rental_date < '2005-07-01') AS jun,
  SUM(rental_date >= '2005-07-01' AND rental_date < '2005-08-01') AS jul,
  SUM(rental_date >= '2005-08-01' AND rental_date < '2005-09-01') AS aug
FROM rental GROUP BY customer_id ORDER BY customer_id LIMIT 10;
```

In MySQL a true condition equals 1 and a false one equals 0, so `SUM(rating = 'G')` is a shorter form of the CASE pattern. Both are correct.

---

## Module 3: Combining tables

### Day 14: INNER JOIN

**Concept description**

Data is split across tables so that nothing is stored twice (a customer's name is stored once, not on every rental). A **JOIN** puts related rows from two tables side by side. An **INNER JOIN** (written JOIN for short) keeps only rows that have a match in both tables, according to the condition in **ON**, which almost always compares a foreign key to the primary key it points to. A **table alias** (`FROM rental r`) shortens names, and you write `r.customer_id` to say which table a column comes from. Rows without a match are dropped.

**How we will learn it**

1. Write the join in this order: first table, JOIN, second table, ON linking condition.
2. Alias both tables and prefix every column with its alias.
3. Start with rental joined to customer, then check row counts.
4. Ask yourself for every join: what is the key on each side?

**Practice questions**

1. (Easy) Show each film's title with its language name (first 10 rows).
2. (Easy) Show each rental\_id with the first and last name of the customer who made it (first 10 rentals).
3. (Medium) Show each customer's name with their street address from address.
4. (Medium) Show each staff member's name and address.
5. (Medium) Show payments over 10.00 with the customer's name.
6. (Medium) Join rental to customer and count the rows. Is it equal to the number of rentals?

**Answers**

```sql
-- 1
SELECT f.title, l.name AS language
FROM film f JOIN language l ON l.language_id = f.language_id LIMIT 10;
-- 2
SELECT r.rental_id, c.first_name, c.last_name
FROM rental r JOIN customer c ON c.customer_id = r.customer_id
ORDER BY r.rental_id LIMIT 10;
-- 3
SELECT c.first_name, c.last_name, a.address
FROM customer c JOIN address a ON a.address_id = c.address_id;
-- 4
SELECT s.first_name, s.last_name, a.address
FROM staff s JOIN address a ON a.address_id = s.address_id;
-- 5
SELECT c.first_name, c.last_name, p.amount
FROM payment p JOIN customer c ON c.customer_id = p.customer_id
WHERE p.amount > 10.00;
-- 6  16044: every rental has exactly one customer, so nothing is lost or duplicated
SELECT COUNT(*) FROM rental r JOIN customer c ON c.customer_id = r.customer_id;
```

---

### Day 15: LEFT JOIN and RIGHT JOIN

**Concept description**

An INNER JOIN hides rows without a match. A **LEFT JOIN** keeps every row from the left table and fills the right table's columns with NULL when there is no match. A **RIGHT JOIN** is the mirror image; you can always rewrite it as a LEFT JOIN by swapping the tables, and most people do. Where you put a filter on the right table matters. In **ON**, it limits which right rows may match, so left rows are kept. In **WHERE**, it removes rows after the join, which wipes out the NULL rows and quietly turns your LEFT JOIN into an INNER JOIN. Also count matches with `COUNT(right_table.key)`, not `COUNT(*)`, otherwise an unmatched row still counts as 1.

**How we will learn it**

1. Join film to inventory with LEFT JOIN and look for NULLs in the inventory columns.
2. Count copies per film using `COUNT(i.inventory_id)`.
3. Run the same filter once in ON and once in WHERE and compare row counts.

**Practice questions**

1. (Easy) List every film with its number of inventory copies. Which films have zero?
2. (Easy) Write question 1 again using a RIGHT JOIN.
3. (Medium) For every actor, show the number of films they appear in (zero if none).
4. (Medium) List every language with the number of films in it, including languages with none.
5. (Hard) Join customer to rental with the July 2005 filter first in ON, then in WHERE. Compare the row counts and explain the difference.

**Answers**

```sql
-- 1  several dozen films have zero copies
SELECT f.film_id, f.title, COUNT(i.inventory_id) AS copies
FROM film f LEFT JOIN inventory i ON i.film_id = f.film_id
GROUP BY f.film_id, f.title
ORDER BY copies, f.title;
-- 2
SELECT f.film_id, f.title, COUNT(i.inventory_id) AS copies
FROM inventory i RIGHT JOIN film f ON i.film_id = f.film_id
GROUP BY f.film_id, f.title;
-- 3
SELECT a.actor_id, a.first_name, a.last_name, COUNT(fa.film_id) AS films
FROM actor a LEFT JOIN film_actor fa ON fa.actor_id = a.actor_id
GROUP BY a.actor_id, a.first_name, a.last_name;
-- 4  only English has films
SELECT l.name, COUNT(f.film_id) AS films
FROM language l LEFT JOIN film f ON f.language_id = l.language_id
GROUP BY l.language_id, l.name;
-- 5  The ON version keeps all 599 customers (those without July rentals get NULLs),
--    so it returns at least 599 rows. The WHERE version removes the NULL rows.
SELECT COUNT(*) FROM customer c LEFT JOIN rental r
  ON r.customer_id = c.customer_id
 AND r.rental_date >= '2005-07-01' AND r.rental_date < '2005-08-01';
SELECT COUNT(*) FROM customer c LEFT JOIN rental r ON r.customer_id = c.customer_id
WHERE r.rental_date >= '2005-07-01' AND r.rental_date < '2005-08-01';
```

---

### Day 16: Multi-table joins and cardinality

**Concept description**

Real questions usually need three or more tables, so you chain joins: each new JOIN links to a table already in the query. **Cardinality** describes how rows relate: one customer has many rentals (**one-to-many**), and films and actors are **many-to-many**, connected through a **bridge table** (film\_actor) that holds one row per pair. Joining along a one-to-many link repeats the 'one' side once per matching row, so totals can be inflated. When in doubt, count rows before and after each join.

**How we will learn it**

1. Build the join one step at a time. Run it after each added table and check the row count.
2. Follow foreign keys: customer to address to city to country.
3. Compare the plain row count with COUNT(DISTINCT film\_id) after joining film to film\_actor.

**Practice questions**

1. (Easy) Show each customer's name with their city and country (first 10 rows).
2. (Easy) Show each film's title with its category name (first 10 rows).
3. (Medium) List the actors in ACADEMY DINOSAUR.
4. (Medium) For each rental show the customer name, film title and rental\_date (first 10 rows).
5. (Medium) Is the row count of question 4 equal to the number of rentals? Explain.
6. (Hard) Join film to film\_actor and compare the row count with COUNT(DISTINCT f.film\_id). Explain why this matters when you verify a report.
7. (Hard) Show the number of rentals per film category, highest first.

**Answers**

```sql
-- 1
SELECT c.first_name, c.last_name, ci.city, co.country
FROM customer c
JOIN address a ON a.address_id = c.address_id
JOIN city ci ON ci.city_id = a.city_id
JOIN country co ON co.country_id = ci.country_id LIMIT 10;
-- 2
SELECT f.title, cat.name AS category
FROM film f
JOIN film_category fc ON fc.film_id = f.film_id
JOIN category cat ON cat.category_id = fc.category_id LIMIT 10;
-- 3
SELECT a.first_name, a.last_name
FROM film f
JOIN film_actor fa ON fa.film_id = f.film_id
JOIN actor a ON a.actor_id = fa.actor_id
WHERE f.title = 'ACADEMY DINOSAUR';
-- 4 and 5  yes, 16044: each rental has exactly one customer and one inventory copy
SELECT r.rental_id, c.first_name, c.last_name, f.title, r.rental_date
FROM rental r
JOIN customer c ON c.customer_id = r.customer_id
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id LIMIT 10;
-- 6  The row count is the number of film-actor pairs (about 5,400), far more than
--    the number of films, because each film repeats once per actor. Summing a
--    film-level column here would over-count.
SELECT COUNT(*), COUNT(DISTINCT f.film_id)
FROM film f JOIN film_actor fa ON fa.film_id = f.film_id;
-- 7
SELECT cat.name, COUNT(*) AS rentals
FROM rental r
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film_category fc ON fc.film_id = i.film_id
JOIN category cat ON cat.category_id = fc.category_id
GROUP BY cat.name ORDER BY rentals DESC;
```

---

### Day 17: Anti-joins, finding what is missing

**Concept description**

An **anti-join** finds rows in one table that have no match in another: films never stocked, customers who never rented, payments with no rental. The standard recipe is a LEFT JOIN followed by `WHERE right_table.key IS NULL`. The test column must be one that can never be NULL in a genuine match (use the right table's primary key). Anti-joins are the core of data-integrity checks. Two alternatives, NOT IN and NOT EXISTS, come on Days 21 and 23.

**How we will learn it**

1. LEFT JOIN film to inventory, then keep only rows where `inventory_id IS NULL`.
2. Read the logic aloud: films that have no matching inventory row.
3. Repeat for a three-table chain (film to inventory to rental).

**Practice questions**

1. (Easy) Find films that have no inventory copies.
2. (Easy) Find customers who have never rented a film, and customers who have never made a payment.
3. (Easy) Find actors who appear in no film.
4. (Medium) Find payments with no linked rental (rental\_id IS NULL), and rentals that have no payment.
5. (Medium) Find inventory copies that were never rented.
6. (Hard) Find films that were never rented at all, through the chain film to inventory to rental. This is a very common interview question.

**Answers**

```sql
-- 1
SELECT f.film_id, f.title FROM film f
LEFT JOIN inventory i ON i.film_id = f.film_id
WHERE i.inventory_id IS NULL;
-- 2  expect no rows from both in standard Sakila
SELECT c.customer_id FROM customer c
LEFT JOIN rental r ON r.customer_id = c.customer_id WHERE r.rental_id IS NULL;
SELECT c.customer_id FROM customer c
LEFT JOIN payment p ON p.customer_id = c.customer_id WHERE p.payment_id IS NULL;
-- 3
SELECT a.actor_id, a.first_name, a.last_name FROM actor a
LEFT JOIN film_actor fa ON fa.actor_id = a.actor_id WHERE fa.film_id IS NULL;
-- 4  payments with no rental; rentals with no payment
SELECT payment_id FROM payment WHERE rental_id IS NULL;
SELECT r.rental_id FROM rental r
LEFT JOIN payment p ON p.rental_id = r.rental_id WHERE p.payment_id IS NULL;
-- 5
SELECT i.inventory_id FROM inventory i
LEFT JOIN rental r ON r.inventory_id = i.inventory_id WHERE r.rental_id IS NULL;
-- 6  includes films that have no inventory at all
SELECT f.film_id, f.title FROM film f
LEFT JOIN inventory i ON i.film_id = f.film_id
LEFT JOIN rental r ON r.inventory_id = i.inventory_id
WHERE r.rental_id IS NULL;
```

For question 4, deciding whether rentals without payments are a bug or normal data is part of the skill. Write down your reasoning.

---

### Day 18: Self joins and CROSS JOIN

**Concept description**

A **self join** joins a table to itself, using two different aliases, to compare rows within the same table (pairs of actors with the same last name, an employee and their manager). To avoid pairing a row with itself and listing every pair twice, add a condition such as `a1.actor_id < a2.actor_id`. A **CROSS JOIN** pairs every row of one table with every row of another (a **Cartesian product**: M rows times N rows), which is useful for building every combination, such as every store with every category, which you then LEFT JOIN to counts so that zeros show up.

**How we will learn it**

1. Join actor to actor on last\_name, then add the less-than condition to remove self-pairs and mirrors.
2. CROSS JOIN store and category and count the rows (2 times 16).
3. Left-join counts onto the combination list so empty combinations show 0.

**Practice questions**

1. (Easy) Find pairs of actors who share a last name.
2. (Medium) Find pairs of films with the same length and the same rating (first 20 pairs).
3. (Easy) CROSS JOIN every store with every category. How many rows?
4. (Hard) For each store and category, count inventory copies, including zeros.
5. (Medium) Find pairs of customers sharing the same address\_id (possible duplicate accounts).
6. (Medium) Show each store with its manager's name. Why is this not a self join and why does it need no recursion?

**Answers**

```sql
-- 1
SELECT a1.actor_id, a1.first_name, a2.actor_id, a2.first_name, a1.last_name
FROM actor a1 JOIN actor a2
  ON a1.last_name = a2.last_name AND a1.actor_id < a2.actor_id;
-- 2
SELECT f1.film_id, f1.title, f2.film_id, f2.title, f1.length, f1.rating
FROM film f1 JOIN film f2
  ON f1.length = f2.length AND f1.rating = f2.rating AND f1.film_id < f2.film_id
LIMIT 20;
-- 3  32 rows
SELECT s.store_id, c.name FROM store s CROSS JOIN category c;
-- 4
SELECT s.store_id, c.name, COUNT(i.inventory_id) AS copies
FROM store s
CROSS JOIN category c
LEFT JOIN film_category fc ON fc.category_id = c.category_id
LEFT JOIN inventory i ON i.film_id = fc.film_id AND i.store_id = s.store_id
GROUP BY s.store_id, c.name;
-- 5  likely no rows; an empty result is a valid answer to a data-quality check
SELECT c1.customer_id, c2.customer_id, c1.address_id
FROM customer c1 JOIN customer c2
  ON c1.address_id = c2.address_id AND c1.customer_id < c2.customer_id;
-- 6  The manager is a different table (staff), reached by one foreign key,
--    and only one level exists, so there is no chain to follow.
SELECT s.store_id, m.first_name, m.last_name
FROM store s JOIN staff m ON m.staff_id = s.manager_staff_id;
```

---

### Day 19: Set operations (UNION, INTERSECT, EXCEPT)

**Concept description**

A JOIN puts tables side by side. A **set operation** stacks the results of two SELECT statements on top of each other. **UNION** combines them and removes duplicate rows; **UNION ALL** keeps every row and is faster. **INTERSECT** returns rows found in both results; **EXCEPT** returns rows in the first result that are not in the second (both need MySQL 8.0.31 or newer). Rules: both SELECTs must return the same number of columns with compatible types, the column names come from the first SELECT, and a final ORDER BY applies to the whole result. Many INTERSECT and EXCEPT queries can also be written with a JOIN or EXISTS, and MySQL has no FULL OUTER JOIN, so UNION is the workaround.

**How we will learn it**

1. Run two small SELECTs on the same table joined by UNION, then switch to UNION ALL and compare row counts.
2. Try INTERSECT and EXCEPT on names that appear in both actor and customer.
3. Rewrite the INTERSECT with an INNER JOIN and check you get the same rows.
4. Simulate a FULL OUTER JOIN as LEFT JOIN UNION RIGHT JOIN.

**Practice questions**

1. (Medium) Build one deduplicated list of every city that appears as a customer address or a staff address.
2. (Easy) Combine every customer's and every staff member's first and last name into one list, duplicates allowed.
3. (Easy) Combine first names from actor and customer with UNION, then UNION ALL. Compare the row counts.
4. (Hard) Find (first\_name, last\_name) pairs that exist in both actor and customer (INTERSECT), then rewrite it with a JOIN.
5. (Hard) Find countries that have customers but no staff members (EXCEPT).
6. (Hard) Simulate a FULL OUTER JOIN between city and address. Are there cities with no addresses?

**Answers**

```sql
-- 1
SELECT ci.city FROM customer c
  JOIN address a ON a.address_id = c.address_id
  JOIN city ci ON ci.city_id = a.city_id
UNION
SELECT ci.city FROM staff s
  JOIN address a ON a.address_id = s.address_id
  JOIN city ci ON ci.city_id = a.city_id;
-- 2  601 rows
SELECT first_name, last_name FROM customer
UNION ALL
SELECT first_name, last_name FROM staff;
-- 3  UNION ALL returns 799 rows (200 + 599); UNION returns fewer
SELECT first_name FROM actor UNION SELECT first_name FROM customer;
SELECT first_name FROM actor UNION ALL SELECT first_name FROM customer;
-- 4
SELECT first_name, last_name FROM actor
INTERSECT
SELECT first_name, last_name FROM customer;
SELECT DISTINCT a.first_name, a.last_name
FROM actor a JOIN customer c
  ON c.first_name = a.first_name AND c.last_name = a.last_name;
-- 5
SELECT co.country FROM customer c
  JOIN address a ON a.address_id = c.address_id
  JOIN city ci ON ci.city_id = a.city_id
  JOIN country co ON co.country_id = ci.country_id
EXCEPT
SELECT co.country FROM staff s
  JOIN address a ON a.address_id = s.address_id
  JOIN city ci ON ci.city_id = a.city_id
  JOIN country co ON co.country_id = ci.country_id;
-- 6  yes: many cities have no address rows
SELECT ci.city_id, ci.city, a.address_id FROM city ci LEFT JOIN address a ON a.city_id = ci.city_id
UNION
SELECT ci.city_id, ci.city, a.address_id FROM city ci RIGHT JOIN address a ON a.city_id = ci.city_id;
```

---

### Day 20: Checkpoint 2, Summaries and joins

**Concept description**

No new concepts. Today combines Modules 1 to 3: filtering, aggregation, CASE and joins in single queries. Real questions always mix these. Spend about 10 minutes per problem and note which one slows you down.

**How we will learn it**

1. For each problem, first write in words which tables you need and how they link.
2. Build the join, check the row count, then add filtering and grouping.
3. Check the answers only after your query runs.

**Practice questions**

1. (Medium) Find the top 5 customers by number of rentals, showing their names.
2. (Medium) Find films in the Comedy category priced above 2.99, sorted alphabetically.
3. (Medium) Count active and inactive customers per store, in one row per store.
4. (Medium) Find the average payment amount per store (a payment belongs to the store of the staff member who took it).
5. (Hard) List every customer who lives in Canada, with their city.
6. (Hard) For payments linked to a rental, compare the amount with the film's rental\_rate and count how many are MATCH, HIGHER or LOWER.

**Answers**

```sql
-- 1
SELECT c.customer_id, c.first_name, c.last_name, COUNT(*) AS rentals
FROM customer c JOIN rental r ON r.customer_id = c.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
ORDER BY rentals DESC, c.customer_id LIMIT 5;
-- 2
SELECT f.title FROM film f
JOIN film_category fc ON fc.film_id = f.film_id
JOIN category cat ON cat.category_id = fc.category_id
WHERE cat.name = 'Comedy' AND f.rental_rate > 2.99 ORDER BY f.title;
-- 3
SELECT store_id,
       SUM(active = 1) AS active_customers,
       SUM(active = 0) AS inactive_customers
FROM customer GROUP BY store_id;
-- 4
SELECT s.store_id, AVG(p.amount) AS avg_payment
FROM payment p JOIN staff s ON s.staff_id = p.staff_id
GROUP BY s.store_id;
-- 5
SELECT c.first_name, c.last_name, ci.city
FROM customer c
JOIN address a ON a.address_id = c.address_id
JOIN city ci ON ci.city_id = a.city_id
JOIN country co ON co.country_id = ci.country_id
WHERE co.country = 'Canada' ORDER BY c.last_name, c.first_name;
-- 6  HIGHER can be legitimate: late fees raise the amount
SELECT CASE WHEN p.amount = f.rental_rate THEN 'MATCH'
            WHEN p.amount > f.rental_rate THEN 'HIGHER'
            ELSE 'LOWER' END AS comparison,
       COUNT(*) AS payments
FROM payment p
JOIN rental r ON r.rental_id = p.rental_id
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id
GROUP BY comparison;
```

---

## Module 4: Subqueries and CTEs

### Day 21: Subqueries in WHERE (scalar, IN, ANY / ALL, row)

**Concept description**

A **subquery** is a SELECT nested inside another SELECT, written in parentheses. A **scalar subquery** returns exactly one value (one row, one column), so it can be used anywhere a value fits: `WHERE length > (SELECT AVG(length) FROM film)`. A subquery that returns one column can feed **IN** or **NOT IN**. **ANY** and **ALL** compare a value with a whole set: `> ANY` means greater than at least one value, `> ALL` means greater than every value. A **row subquery** compares several columns at once: `(a, b) IN (SELECT ...)`. In this form the inner query runs independently of the outer one. Beware: if a NOT IN subquery can return NULL, the whole condition is never true (Day 7), so make sure the compared column is NOT NULL or filter NULLs out.

**How we will learn it**

1. Run the inner SELECT by itself first, then paste it into the outer query.
2. Build a nested IN chain across tables, one level at a time.
3. Compare ANY with ALL on the same list.
4. Test a row subquery with two columns.

**Practice questions**

1. (Easy) Find films longer than the average film length.
2. (Medium) Find the film(s) with the highest rental\_rate, using a subquery on MAX.
3. (Medium) Find customers who have rented ACADEMY DINOSAUR (nest through inventory and rental).
4. (Medium) Find actors who appear in at least one Horror film.
5. (Medium) Compare `length > ANY` with `length > ALL` over the lengths of G-rated films. Which returns more rows and why?
6. (Medium) Row subquery: find films with the same (rating, length) pair as ACADEMY DINOSAUR.
7. (Hard) Find films never rented using NOT IN. Why is it safe here, and what would make it dangerous?

**Answers**

```sql
-- 1
SELECT title, length FROM film WHERE length > (SELECT AVG(length) FROM film);
-- 2
SELECT title, rental_rate FROM film
WHERE rental_rate = (SELECT MAX(rental_rate) FROM film);
-- 3
SELECT customer_id, first_name, last_name FROM customer WHERE customer_id IN (
  SELECT r.customer_id FROM rental r WHERE r.inventory_id IN (
    SELECT i.inventory_id FROM inventory i
    WHERE i.film_id = (SELECT film_id FROM film WHERE title = 'ACADEMY DINOSAUR')));
-- 4
SELECT actor_id, first_name, last_name FROM actor WHERE actor_id IN (
  SELECT fa.actor_id FROM film_actor fa WHERE fa.film_id IN (
    SELECT fc.film_id FROM film_category fc
    WHERE fc.category_id = (SELECT category_id FROM category WHERE name = 'Horror')));
-- 5  ANY means longer than the shortest G film, so it returns far more rows.
--    ALL means longer than the longest G film, so it returns fewer.
SELECT COUNT(*) FROM film WHERE length > ANY (SELECT length FROM film WHERE rating = 'G');
SELECT COUNT(*) FROM film WHERE length > ALL (SELECT length FROM film WHERE rating = 'G');
-- 6
SELECT title FROM film
WHERE (rating, length) IN (SELECT rating, length FROM film WHERE title = 'ACADEMY DINOSAUR');
-- 7  inventory.film_id is NOT NULL, so no NULL can poison the list. Compare with
--    your Day 17 anti-join result: the counts must match.
SELECT film_id, title FROM film WHERE film_id NOT IN (
  SELECT i.film_id FROM inventory i JOIN rental r ON r.inventory_id = i.inventory_id);
```

---

### Day 22: Derived tables (subqueries in FROM)

**Concept description**

A subquery in the FROM clause behaves like a temporary table, called a **derived table**. It must have an alias. Derived tables let you aggregate and then work with the aggregated results again: average the per-customer totals, keep the top few groups, or join a summary back to a detail table. If you forget the alias, MySQL raises error 1248. They are the stepping stone to CTEs (Day 24), which do the same job more readably.

**How we will learn it**

1. Write the inner query alone (for example total payment per customer) and run it.
2. Wrap it in parentheses in FROM and give it an alias.
3. Select from the alias, filter it, or join it to another table.
4. Deliberately leave out the alias and read the error.

**Practice questions**

1. (Medium) Find customers whose total payments are above the average total payment per customer.
2. (Medium) Find the top 5 customers by total spend, joined back to customer for their names.
3. (Easy) Find the average number of rentals per customer.
4. (Hard) Using a derived table of revenue per category, return the top 3 categories.
5. (Medium) Find actors who appear in more than 20 films.
6. (Easy) Run `SELECT * FROM (SELECT 1);` and read the error.

**Answers**

```sql
-- 1
SELECT t.customer_id, t.total
FROM (SELECT customer_id, SUM(amount) AS total FROM payment GROUP BY customer_id) t
WHERE t.total > (SELECT AVG(x.total)
                 FROM (SELECT SUM(amount) AS total FROM payment GROUP BY customer_id) x);
-- 2
SELECT c.customer_id, c.first_name, c.last_name, t.total
FROM (SELECT customer_id, SUM(amount) AS total FROM payment
      GROUP BY customer_id ORDER BY total DESC LIMIT 5) t
JOIN customer c ON c.customer_id = t.customer_id
ORDER BY t.total DESC;
-- 3
SELECT AVG(t.n) FROM (SELECT COUNT(*) AS n FROM rental GROUP BY customer_id) t;
-- 4
SELECT t.category, t.revenue
FROM (SELECT cat.name AS category, SUM(p.amount) AS revenue
      FROM payment p
      JOIN rental r ON r.rental_id = p.rental_id
      JOIN inventory i ON i.inventory_id = r.inventory_id
      JOIN film_category fc ON fc.film_id = i.film_id
      JOIN category cat ON cat.category_id = fc.category_id
      GROUP BY cat.name) t
ORDER BY t.revenue DESC LIMIT 3;
-- 5
SELECT a.actor_id, a.first_name, a.last_name, t.films
FROM actor a
JOIN (SELECT actor_id, COUNT(*) AS films FROM film_actor GROUP BY actor_id) t
  ON t.actor_id = a.actor_id
WHERE t.films > 20 ORDER BY t.films DESC;
-- 6  ERROR 1248: Every derived table must have its own alias
SELECT * FROM (SELECT 1);
```

---

### Day 23: Correlated subqueries and EXISTS

**Concept description**

A **correlated subquery** refers to a column of the outer query, so it is evaluated once per outer row: 'for this film, what is the average length of films with the same rating?'. **EXISTS** is a yes/no test: `WHERE EXISTS (SELECT 1 FROM ...)` is true if the subquery returns at least one row, and **NOT EXISTS** is the reverse; what the subquery selects does not matter. EXISTS is the safest way to write an anti-join because, unlike NOT IN, a NULL cannot break it. A subquery in the SELECT list returns one value per row. A plain JOIN can repeat rows where EXISTS cannot, because EXISTS only asks whether a match exists.

**How we will learn it**

1. Write a correlated subquery and note which column links inner to outer.
2. Write the same filter three ways: IN, EXISTS and JOIN, and compare counts.
3. Turn an anti-join from Day 17 into NOT EXISTS.

**Practice questions**

1. (Hard) Find films longer than the average length of films with the same rating.
2. (Medium) Find customers who have made at least one payment, using EXISTS.
3. (Medium) Find films never rented using NOT EXISTS and compare with Day 17 question 6.
4. (Medium) Show each customer's name and number of rentals using a subquery in the SELECT list.
5. (Medium) Show each customer's most recent rental\_date using a correlated MAX.
6. (Hard) Count customers who rented at least one PG film using IN, then EXISTS, then JOIN. Why does the JOIN version need DISTINCT?
7. (Hard, stretch) Find stores that carry at least one copy of every category (double NOT EXISTS).

**Answers**

```sql
-- 1
SELECT f.title, f.rating, f.length FROM film f
WHERE f.length > (SELECT AVG(f2.length) FROM film f2 WHERE f2.rating = f.rating);
-- 2
SELECT c.customer_id FROM customer c
WHERE EXISTS (SELECT 1 FROM payment p WHERE p.customer_id = c.customer_id);
-- 3
SELECT f.film_id, f.title FROM film f
WHERE NOT EXISTS (SELECT 1 FROM inventory i JOIN rental r ON r.inventory_id = i.inventory_id
                  WHERE i.film_id = f.film_id);
-- 4
SELECT c.customer_id, c.first_name, c.last_name,
       (SELECT COUNT(*) FROM rental r WHERE r.customer_id = c.customer_id) AS rentals
FROM customer c;
-- 5
SELECT c.customer_id,
       (SELECT MAX(r.rental_date) FROM rental r WHERE r.customer_id = c.customer_id) AS last_rental
FROM customer c;
-- 6  all three give the same customer count; JOIN repeats a customer once per PG rental
SELECT COUNT(*) FROM customer c WHERE c.customer_id IN (
  SELECT r.customer_id FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id WHERE f.rating = 'PG');
SELECT COUNT(*) FROM customer c WHERE EXISTS (
  SELECT 1 FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id WHERE r.customer_id = c.customer_id AND f.rating = 'PG');
SELECT COUNT(DISTINCT c.customer_id) FROM customer c
JOIN rental r ON r.customer_id = c.customer_id
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id WHERE f.rating = 'PG';
-- 7  read it as: stores for which no category exists that the store has no copy of
SELECT s.store_id FROM store s WHERE NOT EXISTS (
  SELECT 1 FROM category c WHERE NOT EXISTS (
    SELECT 1 FROM inventory i JOIN film_category fc ON fc.film_id = i.film_id
    WHERE i.store_id = s.store_id AND fc.category_id = c.category_id));
```

---

### Day 24: CTEs (the WITH clause)

**Concept description**

A **CTE** (common table expression) gives a name to a subquery at the top of a statement: `WITH name AS (SELECT ...) SELECT ... FROM name`. It does the same job as a derived table but reads top to bottom instead of inside out, can be referenced several times, and you can define several CTEs separated by commas, where later ones may use earlier ones. A CTE exists only for the one statement that follows it; it is not stored in the database (a view, Day 41, is stored). Use a CTE when a query would otherwise nest more than one level.

**How we will learn it**

1. Take a derived table from Day 22 and move it into a WITH clause.
2. Define two CTEs and join them.
3. Compare readability: count the parentheses before and after.

**Practice questions**

1. (Medium) Using a CTE, find total revenue per category, keeping categories above 1000.
2. (Medium) Using a CTE of rentals per customer, show the top 10 customers.
3. (Medium) Using two CTEs (rentals per customer, payments per customer), list customers where the two counts differ.
4. (Hard) Using a CTE of monthly revenue, show each month's share of total revenue.
5. (Hard) Rewrite Day 23 question 1 with a CTE instead of a correlated subquery.
6. (Easy) Try to use a CTE in a second, separate statement and note the error.

**Answers**

```sql
-- 1
WITH category_revenue AS (
  SELECT cat.name AS category, SUM(p.amount) AS revenue
  FROM payment p
  JOIN rental r ON r.rental_id = p.rental_id
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film_category fc ON fc.film_id = i.film_id
  JOIN category cat ON cat.category_id = fc.category_id
  GROUP BY cat.name)
SELECT category, revenue FROM category_revenue WHERE revenue > 1000 ORDER BY revenue DESC;
-- 2
WITH rc AS (SELECT customer_id, COUNT(*) AS rentals FROM rental GROUP BY customer_id)
SELECT c.first_name, c.last_name, rc.rentals
FROM rc JOIN customer c ON c.customer_id = rc.customer_id
ORDER BY rc.rentals DESC, c.customer_id LIMIT 10;
-- 3
WITH rc AS (SELECT customer_id, COUNT(*) AS rentals FROM rental GROUP BY customer_id),
     pc AS (SELECT customer_id, COUNT(*) AS payments FROM payment GROUP BY customer_id)
SELECT rc.customer_id, rc.rentals, pc.payments
FROM rc JOIN pc ON pc.customer_id = rc.customer_id
WHERE rc.rentals <> pc.payments;
-- 4  DATE_FORMAT is explained on Day 29
WITH monthly AS (
  SELECT DATE_FORMAT(payment_date, '%Y-%m') AS ym, SUM(amount) AS revenue
  FROM payment GROUP BY ym)
SELECT ym, revenue, ROUND(100 * revenue / (SELECT SUM(revenue) FROM monthly), 1) AS pct
FROM monthly ORDER BY ym;
-- 5
WITH avg_by_rating AS (SELECT rating, AVG(length) AS avg_len FROM film GROUP BY rating)
SELECT f.title, f.rating, f.length
FROM film f JOIN avg_by_rating a ON a.rating = f.rating
WHERE f.length > a.avg_len;
-- 6  a CTE vanishes after its statement: error 1146, table does not exist
SELECT * FROM avg_by_rating;
```

---

### Day 25: Recursive CTEs

**Concept description**

A **recursive CTE** refers to itself, which lets SQL generate sequences or walk a hierarchy. It has two parts joined by UNION ALL: the **anchor member** (the starting rows) and the **recursive member** (which reads the rows produced in the previous round and makes new ones). It stops when the recursive member returns no rows, so it needs a **termination condition**. MySQL aborts runaway recursion after `cte_max_recursion_depth` rounds (default 1000). Typical uses: number series, calendar dates (to find days with no activity), and manager-to-employee chains.

**How we will learn it**

1. Start with a counter: anchor `SELECT 1`, recursive member adds 1 until a limit.
2. Raise the limit past 1000 and read the error, then raise the setting.
3. Generate dates and LEFT JOIN them to rentals to find empty days.
4. Walk a small manager hierarchy and build a path string.

**Practice questions**

1. (Easy) Generate the numbers 1 to 20.
2. (Medium) Generate 1 to 2000. What error do you get and how do you raise the limit?
3. (Medium) Generate every date from 2005-05-24 to 2005-08-31.
4. (Hard) LEFT JOIN that calendar to rentals and list days with zero rentals.
5. (Medium) Generate the first 15 Fibonacci numbers.
6. (Hard) Create a small table qa\_emp(id, name, manager\_id) and list each person's full reporting chain as a path, with a level number. (CREATE TABLE and INSERT are formally covered on Day 35; type the statements exactly.)
7. (Medium) Remove the termination condition on purpose with the limit set low. How does MySQL protect you?

**Answers**

```sql
-- 1
WITH RECURSIVE n AS (SELECT 1 AS i UNION ALL SELECT i + 1 FROM n WHERE i < 20)
SELECT i FROM n;
-- 2  error 3636: recursive query aborted after 1001 iterations
SET SESSION cte_max_recursion_depth = 5000;
WITH RECURSIVE n AS (SELECT 1 AS i UNION ALL SELECT i + 1 FROM n WHERE i < 2000)
SELECT COUNT(*) FROM n;
-- 3
WITH RECURSIVE d AS (
  SELECT DATE '2005-05-24' AS day
  UNION ALL
  SELECT day + INTERVAL 1 DAY FROM d WHERE day < '2005-08-31')
SELECT day FROM d;
-- 4
WITH RECURSIVE d AS (
  SELECT DATE '2005-05-24' AS day
  UNION ALL
  SELECT day + INTERVAL 1 DAY FROM d WHERE day < '2005-08-31')
SELECT d.day FROM d
LEFT JOIN rental r ON DATE(r.rental_date) = d.day
WHERE r.rental_id IS NULL;
-- 5  carry the previous and current value
WITH RECURSIVE fib AS (
  SELECT 1 AS n, 0 AS a, 1 AS b
  UNION ALL
  SELECT n + 1, b, a + b FROM fib WHERE n < 15)
SELECT n, a AS fibonacci FROM fib;
-- 6
CREATE TABLE qa_emp (id INT PRIMARY KEY, name VARCHAR(30), manager_id INT);
INSERT INTO qa_emp VALUES (1,'Asha',NULL),(2,'Ravi',1),(3,'Meera',2),(4,'John',2);
WITH RECURSIVE chain AS (
  SELECT id, name, CAST(name AS CHAR(200)) AS path, 1 AS level
  FROM qa_emp WHERE manager_id IS NULL
  UNION ALL
  SELECT e.id, e.name, CONCAT(c.path, ' > ', e.name), c.level + 1
  FROM qa_emp e JOIN chain c ON e.manager_id = c.id)
SELECT * FROM chain ORDER BY path;
-- 7  MySQL stops with error 3636 once the depth limit is reached
SET SESSION cte_max_recursion_depth = 50;
WITH RECURSIVE n AS (SELECT 1 AS i UNION ALL SELECT i + 1 FROM n)
SELECT COUNT(*) FROM n;
```

---

### Day 26: Checkpoint 3, Subqueries and CTEs

**Concept description**

No new concepts. Today you decide, for each question, whether a join, a subquery, EXISTS or a CTE is the clearest tool. There is often more than one right answer; pick the one you could explain to a colleague.

**How we will learn it**

1. Say in one sentence what each question asks and what the result's row represents.
2. Choose a tool, write the query, and check the row count is plausible.
3. Rewrite one problem a second way and confirm both return the same rows.

**Practice questions**

1. (Hard) Find the top 5 films by total revenue.
2. (Hard, stretch) Find customers who have rented from every film category (relational division).
3. (Medium) Find actors who have never appeared in a G-rated film.
4. (Medium) For each customer, count the number of distinct categories they have rented from (first 10 customers).
5. (Hard) For each store, compare the number of inventory copies with the number of rentals recorded against them. Return stores with more copies than rentals (expect none).
6. (Medium) Find categories that have more films than the average category.

**Answers**

```sql
-- 1
SELECT f.title, SUM(p.amount) AS revenue
FROM payment p
JOIN rental r ON r.rental_id = p.rental_id
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id
GROUP BY f.film_id, f.title ORDER BY revenue DESC LIMIT 5;
-- 2  compare each customer's distinct category count with the total number of categories
SELECT c.customer_id, c.first_name, c.last_name FROM customer c
WHERE (SELECT COUNT(DISTINCT fc.category_id)
       FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id
       JOIN film_category fc ON fc.film_id = i.film_id
       WHERE r.customer_id = c.customer_id) = (SELECT COUNT(*) FROM category);
-- 3
SELECT a.actor_id, a.first_name, a.last_name FROM actor a
WHERE NOT EXISTS (SELECT 1 FROM film_actor fa JOIN film f ON f.film_id = fa.film_id
                  WHERE fa.actor_id = a.actor_id AND f.rating = 'G');
-- 4
SELECT r.customer_id, COUNT(DISTINCT fc.category_id) AS categories
FROM rental r
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film_category fc ON fc.film_id = i.film_id
GROUP BY r.customer_id ORDER BY r.customer_id LIMIT 10;
-- 5
SELECT i.store_id, COUNT(DISTINCT i.inventory_id) AS copies, COUNT(r.rental_id) AS rentals
FROM inventory i LEFT JOIN rental r ON r.inventory_id = i.inventory_id
GROUP BY i.store_id HAVING copies > rentals;
-- 6
WITH cat_films AS (SELECT category_id, COUNT(*) AS films FROM film_category GROUP BY category_id)
SELECT c.name, cf.films FROM cat_films cf
JOIN category c ON c.category_id = cf.category_id
WHERE cf.films > (SELECT AVG(films) FROM cat_films);
```

---

## Module 5: Functions for real data

### Day 27: String functions

**Concept description**

A **function** takes input values and returns a value. Real data is messy text: stray spaces, mixed capitals, values packed together. String functions clean and reshape it. Core set: **CONCAT** (join text), **CONCAT\_WS** (join with a separator), **UPPER/LOWER**, **LEFT/RIGHT/SUBSTRING** (cut pieces), **LOCATE** (find position), **SUBSTRING\_INDEX** (text before or after the Nth delimiter), **TRIM** (remove surrounding spaces), **REPLACE**, **LPAD** (pad to a width) and **LENGTH** (bytes) versus **CHAR\_LENGTH** (characters). If any input to CONCAT is NULL, the result is NULL, so wrap nullable columns in COALESCE.

**How we will learn it**

1. Try each function on a literal first: `SELECT UPPER('abc'), SUBSTRING('sakila', 2, 3);`.
2. Apply it to a column and compare before and after.
3. Combine two or three functions to solve a cleaning task, such as extracting an email domain.

**Practice questions**

1. (Easy) Show each actor's name as Lastname, Firstname.
2. (Medium) Show each customer as LAST, First with proper capitalisation (for example SMITH, Mary).
3. (Medium) Extract the email domain of each customer and count customers per domain.
4. (Medium) Count address rows that have leading or trailing spaces in address.
5. (Medium) Find customers whose email contains more than one period.
6. (Medium) Run `SELECT LENGTH('é'), CHAR_LENGTH('é');` and explain the difference.
7. (Hard) Find film titles that become duplicates after LOWER(TRIM(title)).
8. (Hard) Count customers whose email is not already all lowercase (use BINARY). If an application is supposed to store lowercase emails, what does this reveal?
9. (Easy) Build the test email qa\_user0007@test.com from the number 7 using CONCAT and LPAD.

**Answers**

```sql
-- 1
SELECT CONCAT(last_name, ', ', first_name) AS full_name FROM actor;
-- 2
SELECT CONCAT(UPPER(last_name), ', ', UPPER(LEFT(first_name, 1)),
              LOWER(SUBSTRING(first_name, 2))) AS display_name
FROM customer;
-- 3
SELECT SUBSTRING_INDEX(email, '@', -1) AS domain, COUNT(*) AS customers
FROM customer GROUP BY domain;
-- 4
SELECT COUNT(*) FROM address WHERE LENGTH(address) <> LENGTH(TRIM(address));
-- 5  count the periods by removing them and comparing lengths
SELECT email FROM customer
WHERE LENGTH(email) - LENGTH(REPLACE(email, '.', '')) > 1;
-- 6  2 and 1: LENGTH counts bytes, CHAR_LENGTH counts characters (utf8mb4)
SELECT LENGTH('é'), CHAR_LENGTH('é');
-- 7  expect no rows
SELECT LOWER(TRIM(title)) AS t, COUNT(*) FROM film GROUP BY t HAVING COUNT(*) > 1;
-- 8  Sakila stores emails in capitals, so nearly every row is counted. It shows
--    the data does not follow a lowercase rule an application might assume.
SELECT COUNT(*) FROM customer WHERE BINARY email <> LOWER(email);
-- 9
SELECT CONCAT('qa_user', LPAD(7, 4, '0'), '@test.com');
```

---

### Day 28: Pattern matching with REGEXP

**Concept description**

LIKE can only express 'starts with', 'contains' and a single-character wildcard. A **regular expression** (regex) is a compact pattern language for text. In MySQL, `col REGEXP 'pattern'` (or `REGEXP_LIKE`) tests a match, **REGEXP\_REPLACE** substitutes matches and **REGEXP\_SUBSTR** extracts them. Building blocks: `^` start, `$` end, `.` any character, `[abc]` one of these, `[^abc]` none of these, `[0-9]` a digit, `+` one or more, `*` zero or more, `?` optional, `{5}` exactly five, `|` or. Unlike LIKE, a regex matches anywhere inside the text unless you anchor it with `^` and `$`. Matching is case-insensitive under the default collation.

**How we will learn it**

1. Test patterns on literals first: `SELECT 'Apollo 13' REGEXP '[0-9]';`.
2. Anchor with `^` and `$` and watch the difference.
3. Use a regex as a validation rule: find values that do not match the expected format.

**Practice questions**

1. (Easy) Find film titles that start with a vowel.
2. (Easy) Find film titles that contain a digit. Zero rows is a valid result; prove the pattern works on a literal.
3. (Medium) Find titles made of exactly two words of letters.
4. (Medium) Find customer emails that do not match a basic email pattern (expect none).
5. (Medium) Find addresses whose postal\_code is not exactly 5 digits. How many are blank?
6. (Medium) Show phone numbers from address with every non-digit removed.
7. (Hard) Find titles that start with a vowel and end with S, something LIKE cannot express in one condition.

**Answers**

```sql
-- 1
SELECT title FROM film WHERE title REGEXP '^[AEIOU]';
-- 2
SELECT title FROM film WHERE title REGEXP '[0-9]';
SELECT 'Apollo 13' REGEXP '[0-9]';   -- returns 1, so the pattern itself works
-- 3
SELECT title FROM film WHERE title REGEXP '^[A-Za-z]+ [A-Za-z]+$';
-- 4
SELECT email FROM customer
WHERE email NOT REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}$';
-- 5  NULL postal codes are skipped by NOT REGEXP, so count blanks and NULLs separately
SELECT address_id, postal_code FROM address WHERE postal_code NOT REGEXP '^[0-9]{5}$';
SELECT COUNT(*) FROM address WHERE postal_code IS NULL OR postal_code = '';
-- 6
SELECT address_id, phone, REGEXP_REPLACE(phone, '[^0-9]', '') AS digits_only FROM address;
-- 7
SELECT title FROM film WHERE title REGEXP '^[AEIOU].*S$';
```

---

### Day 29: Date and time functions

**Concept description**

Dates are stored as DATE, DATETIME or TIMESTAMP values, and a function lets you extract parts, shift them and measure gaps. Core set: **NOW()** and **CURDATE()** (current moment and date), **DATE\_ADD / DATE\_SUB** with `INTERVAL n unit`, **DATEDIFF** (difference in calendar days), **TIMESTAMPDIFF(unit, start, end)** (difference in any unit), **DATE\_FORMAT** (display text), **YEAR, MONTH, DAYNAME, HOUR, WEEKDAY** and **DATE()** (drop the time). Sakila's data is from 2005 to 2006, so in this course 'today' is '2005-08-01'. Two pitfalls: comparing a date column to a bare date (`= '2005-06-15'` means midnight exactly), and wrapping the column in a function (`DATE(col) = ...`) which is slow on big tables because indexes cannot be used (Day 46).

**How we will learn it**

1. Try the functions on literals: `SELECT DATE_ADD('2005-08-01', INTERVAL 30 DAY);`.
2. Group rentals by weekday and by hour.
3. Measure how long films were kept with TIMESTAMPDIFF.
4. Check @@session.time\_zone and learn which columns are TIMESTAMP.

**Practice questions**

1. (Easy) Find rentals made in the 30 days before 2005-08-01.
2. (Medium) For returned rentals, show the number of days kept, then the average.
3. (Easy) Show payment\_date in three formats: 2005-06-15, Jun 15, 2005 and 15/06/2005.
4. (Medium) Count rentals per weekday, ordered Monday to Sunday.
5. (Medium) Count payments per hour of the day. What is the peak hour?
6. (Medium) Compare `payment_date = '2005-06-15'` with `DATE(payment_date) = '2005-06-15'`. Why does the first usually miss rows?
7. (Hard) Find returns later than rental\_date plus the film's rental\_duration days. Which 10 customers have the most?
8. (Medium) Check the time zone variables. Which kind of column shifts with the time zone, DATETIME or TIMESTAMP?

**Answers**

```sql
-- 1
SELECT rental_id, rental_date FROM rental
WHERE rental_date >= DATE_SUB('2005-08-01', INTERVAL 30 DAY) AND rental_date < '2005-08-01';
-- 2  TIMESTAMPDIFF(DAY, ...) counts whole 24-hour periods
SELECT AVG(TIMESTAMPDIFF(DAY, rental_date, return_date)) AS avg_days_kept
FROM rental WHERE return_date IS NOT NULL;
-- 3
SELECT payment_date,
       DATE_FORMAT(payment_date, '%Y-%m-%d') AS iso,
       DATE_FORMAT(payment_date, '%b %e, %Y') AS long_form,
       DATE_FORMAT(payment_date, '%d/%m/%Y') AS day_first
FROM payment LIMIT 5;
-- 4
SELECT WEEKDAY(rental_date) AS wd, DAYNAME(rental_date) AS day_name, COUNT(*) AS rentals
FROM rental GROUP BY wd, day_name ORDER BY wd;
-- 5
SELECT HOUR(payment_date) AS hr, COUNT(*) AS payments
FROM payment GROUP BY hr ORDER BY payments DESC;
-- 6  The bare date means 2005-06-15 00:00:00, so only payments at exactly
--    midnight match. DATE() fixes the result but blocks index use; a range is best.
SELECT COUNT(*) FROM payment WHERE payment_date = '2005-06-15';
SELECT COUNT(*) FROM payment WHERE DATE(payment_date) = '2005-06-15';
SELECT COUNT(*) FROM payment
WHERE payment_date >= '2005-06-15' AND payment_date < '2005-06-16';
-- 7
SELECT r.customer_id, COUNT(*) AS late_returns
FROM rental r
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id
WHERE r.return_date > r.rental_date + INTERVAL f.rental_duration DAY
GROUP BY r.customer_id ORDER BY late_returns DESC, r.customer_id LIMIT 10;
-- 8  TIMESTAMP values (such as last_update) are stored in UTC and shown in the
--    session time zone. DATETIME values (such as rental_date) never shift.
SELECT @@global.time_zone, @@session.time_zone;
```

---

### Day 30: CAST, implicit conversion, DECIMAL versus FLOAT and rounding

**Concept description**

**CAST(value AS type)** converts a value explicitly. MySQL also converts values **implicitly** when you mix types, and this causes quiet bugs: comparing a string with a number converts the string to a number, so `'10abc' = 10` is true. Division with `/` returns a decimal, **DIV** returns the whole-number part, and `%` returns the remainder. **ROUND(x, n)** rounds, **TRUNCATE(x, n)** cuts, **CEIL** and **FLOOR** round up and down. **FLOAT** and **DOUBLE** store binary approximations, so `0.1 + 0.2` is not exactly `0.3`; **DECIMAL** is exact, which is why money uses DECIMAL. This closes the functions module.

**How we will learn it**

1. Run each small experiment, predict the result first and then explain it.
2. Cast a datetime to a DATE and a decimal to an integer.
3. Finish with a calculation that needs correct rounding.

**Practice questions**

1. (Easy) Run `SELECT 10/3, 10 DIV 3, 10 % 3, ROUND(10/3, 2);` and explain each result.
2. (Medium) Compare `0.1e0 + 0.2e0 = 0.3e0` (FLOAT) with `0.1 + 0.2 = 0.3` (DECIMAL). Explain.
3. (Medium) Predict, then run: `SELECT '10' = 10, '10abc' = 10, '1e1' = 10;`. Why is this dangerous against text columns?
4. (Medium) Cast rental\_date to a DATE and amount to an integer. Does the cast round or truncate?
5. (Hard) For each store (use inventory.store\_id), show the percentage of returned rentals that were late (kept longer than rental\_duration), rounded to one decimal.

**Answers**

```sql
-- 1  3.3333, 3, 1, 3.33
SELECT 10/3, 10 DIV 3, 10 % 3, ROUND(10/3, 2);
-- 2  FLOAT gives 0 (false) because of tiny binary errors; DECIMAL gives 1 (true)
SELECT 0.1e0 + 0.2e0 = 0.3e0 AS float_equal, 0.1 + 0.2 = 0.3 AS decimal_equal;
-- 3  all three are 1. A text column compared with a number is converted row by row,
--    so unexpected values match, and indexes on the text column may be ignored.
SELECT '10' = 10, '10abc' = 10, '1e1' = 10;
-- 4  CAST to SIGNED rounds (4.99 becomes 5); TRUNCATE cuts (4.99 becomes 4)
SELECT CAST(rental_date AS DATE) AS rental_day FROM rental LIMIT 5;
SELECT amount, CAST(amount AS SIGNED) AS casted, TRUNCATE(amount, 0) AS truncated
FROM payment LIMIT 10;
-- 5
SELECT i.store_id,
       ROUND(100 * SUM(CASE WHEN r.return_date > r.rental_date + INTERVAL f.rental_duration DAY
                            THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_late
FROM rental r
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id
WHERE r.return_date IS NOT NULL
GROUP BY i.store_id;
```

---

## Module 6: Window functions for ranking and sequence checks

### Day 31: Window functions, OVER, PARTITION BY and ROW\_NUMBER

**Concept description**

GROUP BY collapses rows into one row per group. A **window function** calculates across a set of related rows (the **window**) but keeps every original row. You write it as `function() OVER (...)`. Inside OVER, **PARTITION BY** splits rows into groups (like GROUP BY, without collapsing), and **ORDER BY** sets the order within each group. **ROW\_NUMBER()** numbers rows 1, 2, 3 within each partition with no ties. Ordinary aggregates also work as window functions: `SUM(amount) OVER (PARTITION BY customer_id)` puts each customer's total on every one of their rows, and an empty `OVER ()` means the whole result. Window functions run after WHERE, GROUP BY and HAVING, so you cannot filter on them directly; compute them in a CTE or derived table and filter outside.

**How we will learn it**

1. Number every film within its rating with ROW\_NUMBER.
2. Add an aggregate window: show each payment next to the customer's total.
3. Try a window function in WHERE, read the error, then fix it with a CTE.
4. Use ROW\_NUMBER = 1 to pick one row per group.

**Practice questions**

1. (Easy) Number the films inside each rating by length, longest first.
2. (Medium) For each customer, show their first rental.
3. (Medium) For each customer, show their latest rental and compare it with your Day 23 correlated MAX result.
4. (Medium) Show each payment with that customer's total spend on the same row.
5. (Hard) Show each customer's total spend and their percentage of overall spend in one query.
6. (Medium) Put ROW\_NUMBER() directly in WHERE, read the error, then fix it with a CTE.
7. (Hard) Duplicate detection: number customers within `LOWER(TRIM(email))` and list rows numbered above 1 (select only; never delete here).

**Answers**

```sql
-- 1
SELECT title, rating, length,
       ROW_NUMBER() OVER (PARTITION BY rating ORDER BY length DESC, film_id) AS rn
FROM film;
-- 2
WITH ranked AS (
  SELECT customer_id, rental_id, rental_date,
         ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY rental_date, rental_id) AS rn
  FROM rental)
SELECT customer_id, rental_id, rental_date FROM ranked WHERE rn = 1;
-- 3  reverse the order; the dates match the correlated MAX from Day 23
WITH ranked AS (
  SELECT customer_id, rental_id, rental_date,
         ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY rental_date DESC, rental_id DESC) AS rn
  FROM rental)
SELECT customer_id, rental_id, rental_date FROM ranked WHERE rn = 1;
-- 4
SELECT payment_id, customer_id, amount,
       SUM(amount) OVER (PARTITION BY customer_id) AS customer_total
FROM payment;
-- 5  a window over aggregated results: SUM of the per-customer SUMs
SELECT customer_id, SUM(amount) AS total,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 3) AS pct_of_all
FROM payment GROUP BY customer_id;
-- 6  fails: window functions are not allowed in WHERE
SELECT customer_id FROM rental WHERE ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY rental_id) = 1;
--    works:
WITH n AS (SELECT customer_id, rental_id,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY rental_id) AS rn FROM rental)
SELECT customer_id, rental_id FROM n WHERE rn = 1;
-- 7  expect no rows in clean Sakila
WITH n AS (SELECT customer_id, email,
           ROW_NUMBER() OVER (PARTITION BY LOWER(TRIM(email)) ORDER BY customer_id) AS rn
           FROM customer)
SELECT customer_id, email FROM n WHERE rn > 1;
```

---

### Day 32: RANK, DENSE\_RANK, NTILE and top-N per group

**Concept description**

ROW\_NUMBER never ties; **RANK()** and **DENSE\_RANK()** do. For values 10, 9, 9, 7: RANK gives 1, 2, 2, 4 (it skips a number after a tie) and DENSE\_RANK gives 1, 2, 2, 3 (no gaps). Choose by the question: 'the top 3 rows exactly' means ROW\_NUMBER; 'everything tied for the top 3 places' means RANK or DENSE\_RANK. **NTILE(n)** splits the ordered rows into n roughly equal buckets (quartiles, deciles). The **top-N per group** pattern is: rank inside a CTE, then filter on the rank outside. This is also why `LIMIT 1 OFFSET 1` is not a safe way to find the second highest value when ties exist.

**How we will learn it**

1. Show ROW\_NUMBER, RANK and DENSE\_RANK side by side and find a tie.
2. Apply the top-N per group pattern.
3. Split customers into spend quartiles with NTILE.

**Practice questions**

1. (Medium) Show ROW\_NUMBER, RANK and DENSE\_RANK of film length within each rating. Find a tie and explain how the three differ.
2. (Medium) Show the 3 longest films in each category with ROW\_NUMBER, then with RANK. Which returns more rows, and why?
3. (Easy) Rank customers by total amount spent and show the top 10.
4. (Hard) Find the second-highest spending customer with DENSE\_RANK. Why can `LIMIT 1 OFFSET 1` give the wrong answer when there are ties?
5. (Medium) Split customers into four spend quartiles with NTILE(4) and count each quartile.
6. (Hard) Show the top 5 customers by total payments in each store (use customer.store\_id).
7. (Hard) For each category, show the film with the most rentals, keeping ties.

**Answers**

```sql
-- 1
SELECT title, rating, length,
  ROW_NUMBER() OVER w AS rn, RANK() OVER w AS rnk, DENSE_RANK() OVER w AS drnk
FROM film WINDOW w AS (PARTITION BY rating ORDER BY length DESC);
-- 2  RANK returns at least as many rows, because tied films share a place
WITH x AS (
  SELECT cat.name AS category, f.title, f.length,
    ROW_NUMBER() OVER (PARTITION BY cat.category_id ORDER BY f.length DESC, f.film_id) AS rn,
    RANK() OVER (PARTITION BY cat.category_id ORDER BY f.length DESC) AS rnk
  FROM film f
  JOIN film_category fc ON fc.film_id = f.film_id
  JOIN category cat ON cat.category_id = fc.category_id)
SELECT category, title, length, rn FROM x WHERE rn <= 3;
-- (repeat the final SELECT with: WHERE rnk <= 3)
-- 3
WITH t AS (SELECT customer_id, SUM(amount) AS total FROM payment GROUP BY customer_id)
SELECT customer_id, total, RANK() OVER (ORDER BY total DESC) AS spend_rank
FROM t ORDER BY spend_rank LIMIT 10;
-- 4  OFFSET 1 skips one row, so if two customers tie for first you get the other
--    first-place customer, not the second-highest amount.
WITH t AS (SELECT customer_id, SUM(amount) AS total FROM payment GROUP BY customer_id),
     r AS (SELECT customer_id, total, DENSE_RANK() OVER (ORDER BY total DESC) AS dr FROM t)
SELECT customer_id, total FROM r WHERE dr = 2;
-- 5
WITH t AS (SELECT customer_id, SUM(amount) AS total FROM payment GROUP BY customer_id),
     q AS (SELECT customer_id, NTILE(4) OVER (ORDER BY total) AS quartile FROM t)
SELECT quartile, COUNT(*) AS customers FROM q GROUP BY quartile;
-- 6
WITH t AS (
  SELECT c.store_id, p.customer_id, SUM(p.amount) AS total
  FROM payment p JOIN customer c ON c.customer_id = p.customer_id
  GROUP BY c.store_id, p.customer_id),
 r AS (SELECT store_id, customer_id, total,
       ROW_NUMBER() OVER (PARTITION BY store_id ORDER BY total DESC, customer_id) AS rn FROM t)
SELECT store_id, customer_id, total FROM r WHERE rn <= 5;
-- 7
WITH t AS (
  SELECT fc.category_id, f.film_id, f.title, COUNT(*) AS rentals
  FROM rental r
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id
  JOIN film_category fc ON fc.film_id = f.film_id
  GROUP BY fc.category_id, f.film_id, f.title),
 r AS (SELECT *, RANK() OVER (PARTITION BY category_id ORDER BY rentals DESC) AS rnk FROM t)
SELECT category_id, title, rentals FROM r WHERE rnk = 1;
```

---

### Day 33: LAG and LEAD, comparing a row with its neighbours

**Concept description**

**LAG(col, n, default)** reads a value from n rows before the current row within the window, and **LEAD** reads from n rows after. With PARTITION BY and ORDER BY they let you compare each row with the previous or next one: days between a customer's rentals, change from yesterday, gaps in a sequence, overlapping bookings. The first row has no previous row, so LAG returns NULL there unless you give a default. They are the standard tool for finding gaps and unusually quiet customers.

**How we will learn it**

1. For one customer, show each rental next to the previous rental date.
2. Turn the two dates into a gap with DATEDIFF.
3. Filter on the gap by putting the window in a CTE.

**Practice questions**

1. (Medium) For customers 1 to 3, show the days since their previous rental.
2. (Medium) Find customers who ever went more than 5 days between two consecutive rentals.
3. (Medium) With LEAD, show the days until each customer's next rental.
4. (Hard) Show daily revenue with the change from the previous day, flagging any day that dropped by more than 50 percent.
5. (Hard) Find gaps in the rental\_id sequence. Is a gap automatically a bug?
6. (Hard) For each inventory copy, find a rental that starts before the previous rental of the same copy was returned.

**Answers**

```sql
-- 1
SELECT customer_id, rental_id, rental_date,
  DATEDIFF(rental_date,
    LAG(rental_date) OVER (PARTITION BY customer_id ORDER BY rental_date, rental_id)) AS days_since_prev
FROM rental WHERE customer_id <= 3 ORDER BY customer_id, rental_date, rental_id;
-- 2
WITH g AS (
  SELECT customer_id, rental_date,
    DATEDIFF(rental_date,
      LAG(rental_date) OVER (PARTITION BY customer_id ORDER BY rental_date, rental_id)) AS gap
  FROM rental)
SELECT DISTINCT customer_id FROM g WHERE gap > 5;
-- 3
SELECT customer_id, rental_id, rental_date,
  DATEDIFF(LEAD(rental_date) OVER (PARTITION BY customer_id ORDER BY rental_date, rental_id),
           rental_date) AS days_to_next
FROM rental WHERE customer_id = 1;
-- 4
WITH daily AS (SELECT DATE(payment_date) AS day, SUM(amount) AS revenue
               FROM payment GROUP BY DATE(payment_date)),
     d2 AS (SELECT day, revenue, LAG(revenue) OVER (ORDER BY day) AS prev FROM daily)
SELECT day, revenue, prev,
       ROUND(100 * (revenue - prev) / prev, 1) AS pct_change,
       CASE WHEN revenue < prev * 0.5 THEN 'DROP' ELSE '' END AS flag
FROM d2;
-- 5  a gap is not automatically a bug: deleted rows or rolled-back inserts also skip ids
WITH s AS (SELECT rental_id, LAG(rental_id) OVER (ORDER BY rental_id) AS prev_id FROM rental)
SELECT prev_id, rental_id FROM s WHERE rental_id - prev_id > 1;
-- 6  expect no rows in clean data
WITH s AS (
  SELECT inventory_id, rental_id, rental_date,
    LAG(return_date) OVER (PARTITION BY inventory_id ORDER BY rental_date, rental_id) AS prev_return
  FROM rental)
SELECT * FROM s WHERE prev_return IS NOT NULL AND rental_date < prev_return;
```

---

### Day 34: Checkpoint 4, Window functions and report checking

**Concept description**

No new concepts. Today you build report-style queries that combine joins, CTEs, window functions and date math. A tester has to reproduce and verify numbers like these, so each one is a small version of a real report you would be asked to check. If a window function behaves oddly, check three things: the PARTITION BY, the ORDER BY and the frame.

**How we will learn it**

1. Write the business question in one sentence before any SQL.
2. Build the data in a CTE first and check it, then add the window.
3. Spot-check one group by hand against your result.

**Practice questions**

1. (Hard) Show the top 3 films by revenue in each store (the store holding the copy).
2. (Hard) Show monthly revenue per store with each month's percentage of that store's total. The percentages for each store must add up to 100.
3. (Hard) Find customers whose most recent rental was more than 30 days before 2005-08-23. The result may be small.
4. (Hard) Show each category's month-over-month revenue change.
5. (Medium) Rank the stores by total revenue.
6. (Medium) Label customers VIP (35 or more rentals), Regular (25 to 34) or Occasional (fewer), and count each label.

**Answers**

```sql
-- 1
WITH t AS (
  SELECT i.store_id, f.title, SUM(p.amount) AS revenue
  FROM payment p
  JOIN rental r ON r.rental_id = p.rental_id
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id
  GROUP BY i.store_id, f.film_id, f.title),
 r AS (SELECT store_id, title, revenue,
        ROW_NUMBER() OVER (PARTITION BY store_id ORDER BY revenue DESC, title) AS rn FROM t)
SELECT store_id, title, revenue FROM r WHERE rn <= 3;
-- 2
WITH m AS (
  SELECT i.store_id, DATE_FORMAT(p.payment_date, '%Y-%m') AS ym, SUM(p.amount) AS revenue
  FROM payment p
  JOIN rental r ON r.rental_id = p.rental_id
  JOIN inventory i ON i.inventory_id = r.inventory_id
  GROUP BY i.store_id, ym)
SELECT store_id, ym, revenue,
       ROUND(100 * revenue / SUM(revenue) OVER (PARTITION BY store_id), 2) AS pct_of_store
FROM m;
-- check: SUM(pct_of_store) per store is 100, give or take rounding
-- 3
SELECT customer_id, MAX(rental_date) AS last_rental
FROM rental GROUP BY customer_id
HAVING MAX(rental_date) < DATE_SUB('2005-08-23', INTERVAL 30 DAY);
-- 4
WITH m AS (
  SELECT cat.name AS category, DATE_FORMAT(p.payment_date, '%Y-%m') AS ym, SUM(p.amount) AS revenue
  FROM payment p
  JOIN rental r ON r.rental_id = p.rental_id
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film_category fc ON fc.film_id = i.film_id
  JOIN category cat ON cat.category_id = fc.category_id
  GROUP BY cat.name, ym)
SELECT category, ym, revenue,
       revenue - LAG(revenue) OVER (PARTITION BY category ORDER BY ym) AS change_vs_prev_month
FROM m;
-- 5
WITH s AS (
  SELECT i.store_id, SUM(p.amount) AS revenue
  FROM payment p
  JOIN rental r ON r.rental_id = p.rental_id
  JOIN inventory i ON i.inventory_id = r.inventory_id
  GROUP BY i.store_id)
SELECT store_id, revenue, RANK() OVER (ORDER BY revenue DESC) AS revenue_rank FROM s;
-- 6
WITH n AS (SELECT customer_id, COUNT(*) AS rentals FROM rental GROUP BY customer_id)
SELECT CASE WHEN rentals >= 35 THEN 'VIP' WHEN rentals >= 25 THEN 'Regular'
            ELSE 'Occasional' END AS label,
       COUNT(*) AS customers
FROM n GROUP BY label;
```

---

## Module 7: Changing data safely, test data, routines and triggers

Until now you only read data. From here you also change it, which can destroy information. **Golden rule: run a SELECT with the same WHERE clause before every UPDATE or DELETE, and only change tables whose names start with qa\_.** Never modify the original Sakila tables.

### Day 35: INSERT, adding rows

**Concept description**

**INSERT INTO table (columns) VALUES (...)** adds a row. Always list the columns explicitly, so the statement does not break when the table changes. One statement can insert several rows (`VALUES (...), (...)`) or copy rows from a query (`INSERT INTO ... SELECT ...`). Columns you leave out take their DEFAULT, or NULL if allowed; a NOT NULL column with no default makes MySQL raise error 1364. An **AUTO\_INCREMENT** column creates the next id itself, and `LAST_INSERT_ID()` returns it. `ROW_COUNT()` reports how many rows the last statement affected. Today you also create your practice copies. `CREATE TABLE ... LIKE` copies the columns and indexes but not foreign keys or triggers, so the qa\_ tables are more forgiving than the originals.

**How we will learn it**

1. Create qa\_ copies of customer, rental and payment and verify the row counts match.
2. Insert one row with an explicit column list and read LAST\_INSERT\_ID().
3. Insert several rows at once, then rows generated by a query.
4. Leave out a required column on purpose and read the error.

**Practice questions**

1. (Easy) Create qa\_customer, qa\_rental and qa\_payment as copies and confirm each row count equals its original.
2. (Easy) Insert one customer into qa\_customer with an explicit column list, then read its id and verify the row.
3. (Medium) Insert three customers in one statement, one with a NULL email, and verify all three.
4. (Hard) Use a recursive CTE with INSERT ... SELECT to add 50 test customers, and verify the count rose by exactly 50.
5. (Medium) Insert a customer without a last\_name. What error do you get and why?
6. (Easy) Run SELECT ROW\_COUNT(); straight after question 3's insert. What does it show?

**Answers**

```sql
-- 1
CREATE TABLE qa_customer LIKE customer;
INSERT INTO qa_customer SELECT * FROM customer;
CREATE TABLE qa_rental LIKE rental;
INSERT INTO qa_rental SELECT * FROM rental;
CREATE TABLE qa_payment LIKE payment;
INSERT INTO qa_payment SELECT * FROM payment;
SELECT (SELECT COUNT(*) FROM qa_customer) AS qa_c, (SELECT COUNT(*) FROM customer) AS c,
       (SELECT COUNT(*) FROM qa_rental) AS qa_r, (SELECT COUNT(*) FROM rental) AS r,
       (SELECT COUNT(*) FROM qa_payment) AS qa_p, (SELECT COUNT(*) FROM payment) AS p;
-- 2  create_date has no default and the Sakila trigger is not copied, so supply it
INSERT INTO qa_customer (store_id, first_name, last_name, email, address_id, create_date)
VALUES (1, 'ASHA', 'TESTER', 'ASHA.TESTER@example.org', 1, NOW());
SELECT LAST_INSERT_ID();
SELECT * FROM qa_customer WHERE customer_id = LAST_INSERT_ID();
-- 3
INSERT INTO qa_customer (store_id, first_name, last_name, email, address_id, create_date)
VALUES (1, 'RAVI', 'TESTER', 'RAVI.TESTER@example.org', 1, NOW()),
       (2, 'MEERA', 'TESTER', NULL, 2, NOW()),
       (2, 'JOHN', 'TESTER', 'JOHN.TESTER@example.org', 2, NOW());
-- 6  ROW_COUNT() is 3: three rows were inserted by the previous statement
SELECT ROW_COUNT();
-- 4  expect 50 new rows, emails qa_user0001@test.com to qa_user0050@test.com
SELECT COUNT(*) FROM qa_customer;
INSERT INTO qa_customer (store_id, first_name, last_name, email, address_id, create_date)
WITH RECURSIVE n AS (SELECT 1 AS i UNION ALL SELECT i + 1 FROM n WHERE i < 50)
SELECT 1, 'TEST', CONCAT('USER', LPAD(i, 4, '0')),
       CONCAT('qa_user', LPAD(i, 4, '0'), '@test.com'), 1, NOW()
FROM n;
SELECT COUNT(*) FROM qa_customer;
-- 5  error 1364: Field 'last_name' doesn't have a default value
INSERT INTO qa_customer (store_id, first_name, address_id, create_date)
VALUES (1, 'NOLAST', 1, NOW());
```

---

### Day 36: UPDATE, changing rows

**Concept description**

**UPDATE table SET column = value WHERE condition** changes existing rows. The WHERE clause decides which rows; without it, every row changes. That is the most common serious data accident, so follow the habit: first SELECT with the same WHERE and check the rows, then run the UPDATE, then check `ROW_COUNT()`. You can UPDATE through a JOIN to fix a table using values from another table. MySQL's **safe-update mode** (`SET SQL_SAFE_UPDATES = 1`) refuses UPDATE and DELETE statements that have no key-based WHERE (error 1175). It is a seat belt, not a plan.

**How we will learn it**

1. SELECT the target rows. Count them.
2. Write the UPDATE with the identical WHERE. Run it.
3. Check `ROW_COUNT()` and re-run the SELECT to see the change.
4. Practise an UPDATE with a JOIN, then trigger safe-update mode.

**Practice questions**

1. (Easy) Set five customers (ids 1 to 5) in qa\_customer to inactive: SELECT first, then UPDATE, then check ROW\_COUNT().
2. (Medium) Lowercase every email in qa\_customer that is not already lowercase, and verify none remain.
3. (Medium) Raise qa\_payment amounts above 8 by 10 percent and compare a few rows with the original payment table.
4. (Hard) Plant a defect (set one qa\_payment row to the wrong customer), then fix every mismatched row with UPDATE ... JOIN against qa\_rental.
5. (Medium) Turn on safe-update mode and try `UPDATE qa_customer SET active = 1;`. What happens?
6. (Medium) Restore the active flag of the original customers from the real customer table with an UPDATE ... JOIN.

**Answers**

```sql
-- 1
SELECT customer_id, active FROM qa_customer WHERE customer_id BETWEEN 1 AND 5;
UPDATE qa_customer SET active = 0 WHERE customer_id BETWEEN 1 AND 5;
SELECT ROW_COUNT();   -- 5
-- 2
SELECT COUNT(*) FROM qa_customer WHERE BINARY email <> LOWER(email);
UPDATE qa_customer SET email = LOWER(email) WHERE BINARY email <> LOWER(email);
SELECT COUNT(*) FROM qa_customer WHERE BINARY email <> LOWER(email);   -- 0
-- 3
UPDATE qa_payment SET amount = ROUND(amount * 1.10, 2) WHERE amount > 8;
SELECT q.payment_id, p.amount AS old_amount, q.amount AS new_amount
FROM qa_payment q JOIN payment p ON p.payment_id = q.payment_id
WHERE q.amount <> p.amount LIMIT 5;
-- 4
UPDATE qa_payment SET customer_id = 2 WHERE payment_id = 1;
UPDATE qa_payment p JOIN qa_rental r ON r.rental_id = p.rental_id
SET p.customer_id = r.customer_id
WHERE p.customer_id <> r.customer_id;
-- 5  ERROR 1175: you are using safe update mode without a key column in WHERE
SET SQL_SAFE_UPDATES = 1;
UPDATE qa_customer SET active = 1;
-- 6  matches only the original customers, not your test rows
UPDATE qa_customer q JOIN customer c ON c.customer_id = q.customer_id
SET q.active = c.active;
```

---

### Day 37: DELETE, TRUNCATE and soft deletes

**Concept description**

**DELETE FROM table WHERE condition** removes rows. Like UPDATE, a missing WHERE removes everything, so SELECT first. **TRUNCATE TABLE** removes all rows at once, resets AUTO\_INCREMENT and cannot be rolled back, because it is a structure-changing statement (DDL), not a row-level one; DELETE is slower but can be undone inside a transaction (Day 39) and fires triggers. **DROP TABLE** removes the table itself. Many applications use a **soft delete**: they keep the row and fill a `deleted_at` column, so history survives, but every query must then remember to filter `deleted_at IS NULL`. `ALTER TABLE` is the statement that changes a table's structure, for example adding a column.

**How we will learn it**

1. SELECT the rows to remove, count them, then DELETE with the same WHERE.
2. Compare DELETE and TRUNCATE on a tiny scratch table, watching the ids.
3. Add a deleted\_at column and soft-delete a few rows.

**Practice questions**

1. (Easy) Remove the 50 generated test customers from qa\_customer (SELECT first) and confirm the count.
2. (Medium) Remove qa\_rental rows that have no payment, using DELETE ... JOIN.
3. (Medium) Create qa\_scratch, insert 3 rows, DELETE all, insert one more, then TRUNCATE and insert once more. What ids do you get?
4. (Medium) Add deleted\_at to qa\_customer and soft-delete three customers. Show only live rows.
5. (Easy) With safe-update mode on, try a DELETE without a key WHERE.
6. (Medium) In your own words: when would you choose DELETE, TRUNCATE, DROP or a soft delete?

**Answers**

```sql
-- 1  50 rows, then the count returns to its earlier value
SELECT COUNT(*) FROM qa_customer WHERE email LIKE 'qa_user%@test.com';
DELETE FROM qa_customer WHERE email LIKE 'qa_user%@test.com';
SELECT ROW_COUNT();
-- 2
SELECT COUNT(*) FROM qa_rental r LEFT JOIN qa_payment p ON p.rental_id = r.rental_id
WHERE p.payment_id IS NULL;
DELETE r FROM qa_rental r LEFT JOIN qa_payment p ON p.rental_id = r.rental_id
WHERE p.payment_id IS NULL;
-- 3  DELETE keeps counting: the next id is 4. TRUNCATE restarts at 1.
CREATE TABLE qa_scratch (id INT AUTO_INCREMENT PRIMARY KEY, note VARCHAR(20));
INSERT INTO qa_scratch (note) VALUES ('a'), ('b'), ('c');
DELETE FROM qa_scratch;
INSERT INTO qa_scratch (note) VALUES ('d');
SELECT * FROM qa_scratch;
TRUNCATE TABLE qa_scratch;
INSERT INTO qa_scratch (note) VALUES ('e');
SELECT * FROM qa_scratch;
-- 4
ALTER TABLE qa_customer ADD COLUMN deleted_at DATETIME NULL;
UPDATE qa_customer SET deleted_at = NOW() WHERE customer_id IN (6, 7, 8);
SELECT customer_id FROM qa_customer WHERE deleted_at IS NULL;
-- 5  ERROR 1175 while SQL_SAFE_UPDATES = 1
SET SQL_SAFE_UPDATES = 1;
DELETE FROM qa_scratch;
-- 6  DELETE: specific rows, undoable in a transaction. TRUNCATE: empty a scratch
--    or staging table fast. DROP: the table is no longer needed. Soft delete: you
--    must keep history, but forgetting the deleted_at filter distorts every count.
```

---

### Day 38: Constraints, error codes and upserts

**Concept description**

A **constraint** is a rule the database enforces so bad data cannot get in. **PRIMARY KEY** (unique, never NULL), **UNIQUE** (no duplicates; NULLs are allowed and repeatable), **NOT NULL**, **DEFAULT** (value used when none is given), **CHECK** (a condition each row must satisfy; enforced from MySQL 8.0.16) and **FOREIGN KEY** (values must exist in another table). A foreign key also has a rule for deletes: **RESTRICT** blocks deleting a parent that has children, **CASCADE** deletes the children too, **SET NULL** blanks the link. Violations raise numbered errors worth recognising: 1048 (NULL in NOT NULL column), 1062 (duplicate key), 1451 (cannot delete a parent row), 1452 (cannot add a child row), 1265 (invalid or truncated value) and 3819 (CHECK failed). An **upsert** inserts a row or, if a unique key already exists, updates it: `INSERT ... ON DUPLICATE KEY UPDATE`. `REPLACE` deletes then inserts, which can fire cascades, so prefer the upsert.

**How we will learn it**

1. Create the two practice tables below.
2. Break each rule on purpose and note the error number.
3. Change the foreign key from RESTRICT to CASCADE and to SET NULL and repeat a delete.
4. Run an upsert.

```sql
CREATE TABLE qa_users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(100) NOT NULL UNIQUE,
  age INT CHECK (age BETWEEN 18 AND 120),
  status ENUM('active','inactive') NOT NULL DEFAULT 'active');
CREATE TABLE qa_orders (
  order_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NULL,
  total DECIMAL(8,2) NOT NULL,
  CONSTRAINT fk_qa_orders_user FOREIGN KEY (user_id) REFERENCES qa_users(id) ON DELETE RESTRICT);
```

**Practice questions**

1. (Easy) Insert a valid user without giving a status and confirm the default.
2. (Medium) Trigger four errors: a duplicate email, a NULL email, an age of 17 and an invalid status. Record each error number.
3. (Medium) Insert A@x.com when a@x.com exists. Why does it fail? Then show that a UNIQUE column accepts several NULLs.
4. (Hard) Insert an order for user 999. Then create an order for a real user and try to delete that user. Repeat the delete after switching the foreign key to CASCADE, then to SET NULL.
5. (Medium) Write an upsert that updates a user's age if the email already exists.
6. (Hard) Before adding a UNIQUE rule on qa\_customer.email, find duplicates ignoring case.

**Answers**

```sql
-- 1
INSERT INTO qa_users (email, age) VALUES ('a@x.com', 30);
SELECT * FROM qa_users;   -- status = active
-- 2
INSERT INTO qa_users (email, age) VALUES ('a@x.com', 31);            -- 1062
INSERT INTO qa_users (email, age) VALUES (NULL, 31);                 -- 1048
INSERT INTO qa_users (email, age) VALUES ('b@x.com', 17);            -- 3819
INSERT INTO qa_users (email, age, status) VALUES ('c@x.com', 40, 'banned');   -- 1265
-- 3  the default collation ignores case, so A@x.com equals a@x.com (1062)
INSERT INTO qa_users (email, age) VALUES ('A@x.com', 31);
CREATE TABLE qa_nulls (v VARCHAR(10) UNIQUE);
INSERT INTO qa_nulls VALUES (NULL), (NULL);   -- allowed
-- 4
INSERT INTO qa_orders (user_id, total) VALUES (999, 10.00);          -- 1452
INSERT INTO qa_orders (user_id, total) VALUES (1, 10.00);
DELETE FROM qa_users WHERE id = 1;                                    -- 1451
ALTER TABLE qa_orders DROP FOREIGN KEY fk_qa_orders_user;
ALTER TABLE qa_orders ADD CONSTRAINT fk_qa_orders_user
  FOREIGN KEY (user_id) REFERENCES qa_users(id) ON DELETE CASCADE;
-- now DELETE removes the user and the order; repeat with ON DELETE SET NULL
-- and the order stays with user_id = NULL
-- 5
INSERT INTO qa_users (email, age) VALUES ('a@x.com', 35) AS new
ON DUPLICATE KEY UPDATE age = new.age;
-- 6  adding a UNIQUE key while duplicates exist fails with 1062
SELECT LOWER(email) AS e, COUNT(*) FROM qa_customer GROUP BY e HAVING COUNT(*) > 1;
ALTER TABLE qa_customer ADD UNIQUE (email);
```

---

### Day 39: Transactions

**Concept description**

A **transaction** groups several statements so they succeed or fail together. The classic example is a money transfer: subtract from one account and add to another, and never only one. Transactions give the **ACID** guarantees: **A**tomic (all or nothing), **C**onsistent (rules stay satisfied), **I**solated (concurrent work does not interfere, Day 40) and **D**urable (committed data survives a crash). By default MySQL runs in **autocommit** mode, where every statement is its own transaction. `START TRANSACTION` opens one, `COMMIT` makes the changes permanent, `ROLLBACK` throws them away, and `SAVEPOINT name` / `ROLLBACK TO name` undo part of the work. Tables must use the InnoDB engine. Structure-changing statements (CREATE, ALTER, DROP, TRUNCATE) end the transaction automatically with an implicit commit.

**How we will learn it**

1. Check `SELECT @@autocommit;`.
2. Create a small accounts table, then do a transfer and ROLLBACK, then repeat and COMMIT.
3. Use a SAVEPOINT to undo only the second of two inserts.
4. Use two connections to see that uncommitted data is invisible to the other one.

**Practice questions**

1. (Easy) Is autocommit on in your session?
2. (Medium) Create qa\_account with two rows. Transfer 10 from account 1 to 2 inside a transaction, ROLLBACK and verify; then repeat with COMMIT.
3. (Medium) Use a SAVEPOINT so that only the first of two inserts into qa\_scratch survives.
4. (Medium) With two connections, insert a row without committing in the first. Can the second see it? What changes after COMMIT?
5. (Medium) Start a transaction, insert a row, then run a CREATE TABLE. Then ROLLBACK. Does the row survive?
6. (Hard) Run an UPDATE with no WHERE inside a transaction, check how many rows it touched, then ROLLBACK. Why is this a useful safety habit?
7. (Medium) A rental and its payment must be saved together. Why should they be in one transaction?

**Answers**

```sql
-- 1  1 means on
SELECT @@autocommit;
-- 2
CREATE TABLE qa_account (id INT PRIMARY KEY, balance DECIMAL(8,2) NOT NULL) ENGINE=InnoDB;
INSERT INTO qa_account VALUES (1, 100.00), (2, 50.00);
START TRANSACTION;
UPDATE qa_account SET balance = balance - 10 WHERE id = 1;
UPDATE qa_account SET balance = balance + 10 WHERE id = 2;
SELECT * FROM qa_account;   -- 90 and 60 inside the transaction
ROLLBACK;
SELECT * FROM qa_account;   -- back to 100 and 50
-- repeat the three statements and finish with COMMIT instead; the change stays
-- 3
START TRANSACTION;
INSERT INTO qa_scratch (note) VALUES ('one');
SAVEPOINT sp1;
INSERT INTO qa_scratch (note) VALUES ('two');
ROLLBACK TO sp1;
COMMIT;   -- only 'one' remains
-- 4  Connection 1: START TRANSACTION; INSERT INTO qa_scratch (note) VALUES ('x');
--    Connection 2: SELECT * FROM qa_scratch;  (the row is not visible)
--    Connection 1: COMMIT;  then Connection 2 sees it.
-- 5  the CREATE TABLE commits first, so the row survives the ROLLBACK
START TRANSACTION;
INSERT INTO qa_scratch (note) VALUES ('before-ddl');
CREATE TABLE qa_tmp (x INT);
ROLLBACK;
SELECT * FROM qa_scratch;
-- 6  you see the damage before it is permanent
SET SQL_SAFE_UPDATES = 0;
START TRANSACTION;
UPDATE qa_customer SET active = 0;
SELECT ROW_COUNT();   -- every row
ROLLBACK;
-- 7  if only one succeeds you have a rental with no payment, or revenue with no
--    rental. One transaction guarantees both are saved or neither.
```

---

### Day 40: Isolation levels, locking and deadlocks

**Concept description**

When several users work at once, **isolation** decides what one transaction can see of another's work. Three anomalies are named: a **dirty read** (seeing uncommitted data), a **non-repeatable read** (the same row reads differently twice in one transaction) and a **phantom read** (a repeated query returns extra rows). The isolation levels are READ UNCOMMITTED, **READ COMMITTED**, **REPEATABLE READ** (the InnoDB default) and SERIALIZABLE, each preventing more anomalies. To protect a row you are about to change, lock it with `SELECT ... FOR UPDATE`; other transactions wanting that row wait, and give up with error 1205 (lock wait timeout). A **deadlock** happens when two transactions each hold a lock the other needs; MySQL detects it, rolls one back, and reports error 1213. The cure is to touch rows in the same order everywhere.

**How we will learn it**

1. Open two query tabs (two connections) and label them A and B.
2. Compare READ COMMITTED with REPEATABLE READ using a repeated SELECT.
3. Hold a row with FOR UPDATE in A and try to change it in B.
4. Create a deadlock with opposite update order and read the report.

**Practice questions**

1. (Easy) Which isolation level is your session using?
2. (Hard) Show a non-repeatable read: under READ COMMITTED A sees B's committed change mid-transaction; under REPEATABLE READ it does not.
3. (Hard) In A lock account 1 with FOR UPDATE; in B try to update it. What happens, and what error appears after the timeout?
4. (Hard) Produce a deadlock between A and B on accounts 1 and 2 and find the report.
5. (Medium) Write a safe 'mark rental returned' update that two clerks cannot both apply.
6. (Medium) How do you find a forgotten open transaction that is holding locks?

**Answers**

```sql
-- 1  REPEATABLE-READ is the default
SELECT @@transaction_isolation;
-- 2  A: SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
--       START TRANSACTION; SELECT balance FROM qa_account WHERE id = 1;
--    B: UPDATE qa_account SET balance = balance + 5 WHERE id = 1;  (autocommit)
--    A: SELECT balance FROM qa_account WHERE id = 1;  -> changed value
--    Repeat with REPEATABLE READ: A still sees the original value until it ends.
-- 3  B waits; after innodb_lock_wait_timeout it fails with error 1205
SET SESSION innodb_lock_wait_timeout = 5;   -- do this in B to wait only 5 seconds
--    A: START TRANSACTION; SELECT * FROM qa_account WHERE id = 1 FOR UPDATE;
--    B: UPDATE qa_account SET balance = 0 WHERE id = 1;
--    A: ROLLBACK;  releases the lock
-- 4  A: START TRANSACTION; UPDATE qa_account SET balance = balance + 1 WHERE id = 1;
--    B: START TRANSACTION; UPDATE qa_account SET balance = balance + 1 WHERE id = 2;
--    A: UPDATE qa_account SET balance = balance + 1 WHERE id = 2;   (waits)
--    B: UPDATE qa_account SET balance = balance + 1 WHERE id = 1;   (deadlock, error 1213)
SHOW ENGINE INNODB STATUS;   -- read the LATEST DETECTED DEADLOCK section
-- 5  only one clerk can match the NULL return_date; check ROW_COUNT() = 1
UPDATE qa_rental SET return_date = NOW() WHERE rental_id = 1 AND return_date IS NULL;
SELECT ROW_COUNT();
-- 6
SELECT trx_id, trx_started, trx_mysql_thread_id FROM information_schema.INNODB_TRX;
```

---

### Day 41: Views

**Concept description**

A **view** is a saved SELECT with a name. It stores no data; each time you query the view, MySQL runs the saved SELECT. Views hide complicated joins behind a simple name, give consistent definitions of business terms (what counts as revenue), and can expose only some columns, which helps with permissions. `CREATE OR REPLACE VIEW` changes one. A simple view (one table, no aggregates, no DISTINCT or GROUP BY) is **updatable**, meaning INSERT and UPDATE work through it; `WITH CHECK OPTION` then blocks changes that would make a row disappear from the view. MySQL has no built-in materialized view (a stored copy that is refreshed); the usual workaround is a summary table that you reload.

**How we will learn it**

1. Read how Sakila's own view is defined with `SHOW CREATE VIEW`.
2. Turn a query from Day 24 into a view with a qa\_ name and query it like a table.
3. Try to insert through an aggregated view and read the error.
4. Build a filtered view WITH CHECK OPTION.

**Practice questions**

1. (Medium) Create view qa\_film\_revenue (film\_id, title, revenue) and query the top 5.
2. (Easy) Read the definition of Sakila's sales\_by\_film\_category. What does it do?
3. (Medium) Create view qa\_customer\_summary with rentals and total\_spend per customer, then query the average spend per rental.
4. (Medium) Try to INSERT into qa\_film\_revenue. Why does it fail?
5. (Easy) Create a view of staff without the password column.
6. (Hard) Create an updatable view of active qa\_customer rows WITH CHECK OPTION and try to insert an inactive customer through it.
7. (Medium) Emulate a materialized view: copy a view into a table and show how to refresh it.

**Answers**

```sql
-- 1
CREATE VIEW qa_film_revenue AS
SELECT f.film_id, f.title, SUM(p.amount) AS revenue
FROM film f
JOIN inventory i ON i.film_id = f.film_id
JOIN rental r ON r.inventory_id = i.inventory_id
JOIN payment p ON p.rental_id = r.rental_id
GROUP BY f.film_id, f.title;
SELECT * FROM qa_film_revenue ORDER BY revenue DESC LIMIT 5;
-- 2  it totals payments per film category using payment, rental, inventory,
--    film_category and category
SHOW CREATE VIEW sales_by_film_category;
-- 3  two subqueries avoid multiplying rows by joining rentals and payments together
CREATE VIEW qa_customer_summary AS
SELECT c.customer_id, c.first_name, c.last_name,
  (SELECT COUNT(*) FROM rental r WHERE r.customer_id = c.customer_id) AS rentals,
  (SELECT COALESCE(SUM(p.amount), 0) FROM payment p WHERE p.customer_id = c.customer_id) AS total_spend
FROM customer c;
SELECT AVG(total_spend / NULLIF(rentals, 0)) AS avg_spend_per_rental FROM qa_customer_summary;
-- 4  error 1471: an aggregated view is not insertable-into, because one row of
--    output stands for many underlying rows
INSERT INTO qa_film_revenue (film_id, title, revenue) VALUES (1, 'X', 1);
-- 5
CREATE VIEW qa_staff_safe AS
SELECT staff_id, first_name, last_name, email, store_id, active FROM staff;
-- 6  error 1369: CHECK OPTION failed
CREATE VIEW qa_active_customers AS
SELECT customer_id, store_id, first_name, last_name, email, address_id, active, create_date
FROM qa_customer WHERE active = 1 WITH CHECK OPTION;
INSERT INTO qa_active_customers (store_id, first_name, last_name, address_id, active, create_date)
VALUES (1, 'VIEW', 'TEST', 1, 0, NOW());
-- 7
CREATE TABLE qa_film_revenue_cache AS SELECT * FROM qa_film_revenue;
-- refresh whenever the data changes:
TRUNCATE TABLE qa_film_revenue_cache;
INSERT INTO qa_film_revenue_cache SELECT * FROM qa_film_revenue;
```

---

### Day 42: Stored procedures and functions

**Concept description**

A **stored program** is SQL logic saved inside the database. A **stored procedure** is run with `CALL`, can take **IN** (input), **OUT** (returned) and **INOUT** parameters, can change data, and can return result sets. A **stored function** returns exactly one value and can be used inside a SELECT like any built-in function. Inside the body you can declare variables (`DECLARE`), branch with IF and CASE, and loop. Because the body contains semicolons, command-line and Workbench scripts change the statement terminator temporarily with `DELIMITER $$`. A function that reads data must declare `READS SQL DATA` (or DETERMINISTIC), otherwise MySQL may refuse to create it. Use stored programs for shared, tested logic; keep complex business rules where they can be version-controlled and tested with the rest of your code.

**How we will learn it**

1. Call one of Sakila's own procedures and read the OUT value.
2. Write a procedure with one input parameter that returns a result set.
3. Add a second parameter and recreate it.
4. Write a function and use it in a SELECT.
5. Test with normal, empty and NULL inputs.

**Practice questions**

1. (Easy) Call Sakila's film\_in\_stock for film 1 in store 1 and read the OUT parameter.
2. (Medium) Create qa\_customer\_rentals(p\_customer\_id) returning that customer's rentals with film titles.
3. (Medium) Add a p\_since date parameter so only rentals on or after that date are returned.
4. (Medium) Create function qa\_customer\_spend(p\_customer\_id) returning the customer's total payments, and use it for the first 5 customers.
5. (Hard) Create qa\_top\_films\_by\_category(p\_category) returning the 5 most rented films of that category.
6. (Medium) Test question 5 with a valid category, an unknown one and NULL. What do you get?
7. (Hard, stretch) Create qa\_store\_rank(p\_store\_id, OUT p\_rank) returning a store's revenue rank.

**Answers**

```sql
-- 1  film_in_stock(film_id, store_id, OUT count)
CALL film_in_stock(1, 1, @n);
SELECT @n;
-- 2
DELIMITER $$
CREATE PROCEDURE qa_customer_rentals(IN p_customer_id INT)
BEGIN
  SELECT r.rental_id, f.title, r.rental_date, r.return_date
  FROM rental r
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id
  WHERE r.customer_id = p_customer_id
  ORDER BY r.rental_date;
END$$
DELIMITER ;
CALL qa_customer_rentals(1);
-- 3  recreate with the extra parameter
DROP PROCEDURE IF EXISTS qa_customer_rentals;
DELIMITER $$
CREATE PROCEDURE qa_customer_rentals(IN p_customer_id INT, IN p_since DATE)
BEGIN
  SELECT r.rental_id, f.title, r.rental_date, r.return_date
  FROM rental r
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id
  WHERE r.customer_id = p_customer_id AND r.rental_date >= p_since
  ORDER BY r.rental_date;
END$$
DELIMITER ;
CALL qa_customer_rentals(1, '2005-07-01');
-- 4
DELIMITER $$
CREATE FUNCTION qa_customer_spend(p_customer_id INT) RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE v_total DECIMAL(10,2);
  SELECT COALESCE(SUM(amount), 0) INTO v_total FROM payment WHERE customer_id = p_customer_id;
  RETURN v_total;
END$$
DELIMITER ;
SELECT customer_id, qa_customer_spend(customer_id) AS spend FROM customer LIMIT 5;
-- 5
DELIMITER $$
CREATE PROCEDURE qa_top_films_by_category(IN p_category VARCHAR(25))
BEGIN
  SELECT f.title, COUNT(*) AS rentals
  FROM rental r
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id
  JOIN film_category fc ON fc.film_id = f.film_id
  JOIN category c ON c.category_id = fc.category_id
  WHERE c.name = p_category
  GROUP BY f.film_id, f.title
  ORDER BY rentals DESC, f.title LIMIT 5;
END$$
DELIMITER ;
CALL qa_top_films_by_category('Action');
-- 6  an unknown category and NULL both return an empty result set, no error
CALL qa_top_films_by_category('NoSuchCategory');
CALL qa_top_films_by_category(NULL);
-- 7
DELIMITER $$
CREATE PROCEDURE qa_store_rank(IN p_store_id INT, OUT p_rank INT)
BEGIN
  SELECT t.rnk INTO p_rank
  FROM (SELECT i.store_id, RANK() OVER (ORDER BY SUM(p.amount) DESC) AS rnk
        FROM payment p
        JOIN rental r ON r.rental_id = p.rental_id
        JOIN inventory i ON i.inventory_id = r.inventory_id
        GROUP BY i.store_id) t
  WHERE t.store_id = p_store_id;
END$$
DELIMITER ;
CALL qa_store_rank(1, @rank);
SELECT @rank;
```

---

### Day 43: Triggers

**Concept description**

A **trigger** is SQL that the database runs automatically when a row is inserted, updated or deleted. It fires **BEFORE** the change (useful to clean or validate values) or **AFTER** it (useful to log or copy), once for each affected row. Inside a trigger, `NEW.column` is the incoming value and `OLD.column` is the previous value. `SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = '...'` stops the statement with your own error. Typical uses: audit trails, normalising data and enforcing rules too complex for a CHECK. Costs: triggers run invisibly, make debugging harder, add time to every write and are easy to forget. Sakila already uses them, for example to fill rental\_date automatically. `CREATE TABLE ... LIKE` does not copy triggers.

**How we will learn it**

1. List the triggers that already exist in Sakila.
2. Write an AFTER UPDATE audit trigger on qa\_customer and test it.
3. Write a BEFORE INSERT trigger that cleans email.
4. Write a BEFORE UPDATE trigger that rejects a bad value with SIGNAL.
5. Check what happens when an update touches several rows.

**Practice questions**

1. (Easy) List Sakila's triggers with table, timing and event.
2. (Hard) Create qa\_customer\_audit and an AFTER UPDATE trigger on qa\_customer that logs email changes, then test it on one customer.
3. (Medium) Create a BEFORE INSERT trigger that lowercases and trims email, then insert a messy email.
4. (Medium) Create a BEFORE UPDATE trigger that rejects an active value other than 0 or 1 and test it.
5. (Hard) Create an AFTER DELETE trigger that copies deleted qa\_customer rows into qa\_customer\_deleted, then delete one customer.
6. (Medium) Update the email of three customers inside a transaction. How many audit rows exist, and what happens to them after ROLLBACK?
7. (Medium) Name two good and two bad uses of triggers.

**Answers**

```sql
-- 1
SELECT trigger_name, event_object_table, action_timing, event_manipulation
FROM information_schema.TRIGGERS WHERE trigger_schema = 'sakila';
-- 2
CREATE TABLE qa_customer_audit (
  audit_id INT AUTO_INCREMENT PRIMARY KEY, customer_id INT,
  old_email VARCHAR(50), new_email VARCHAR(50), changed_at DATETIME);
DELIMITER $$
CREATE TRIGGER qa_customer_email_audit AFTER UPDATE ON qa_customer
FOR EACH ROW
BEGIN
  IF NOT (OLD.email <=> NEW.email) THEN
    INSERT INTO qa_customer_audit (customer_id, old_email, new_email, changed_at)
    VALUES (OLD.customer_id, OLD.email, NEW.email, NOW());
  END IF;
END$$
DELIMITER ;
UPDATE qa_customer SET email = 'changed1@example.org' WHERE customer_id = 10;
SELECT * FROM qa_customer_audit;
-- 3
DELIMITER $$
CREATE TRIGGER qa_customer_clean_email BEFORE INSERT ON qa_customer
FOR EACH ROW
BEGIN
  SET NEW.email = LOWER(TRIM(NEW.email));
END$$
DELIMITER ;
INSERT INTO qa_customer (store_id, first_name, last_name, email, address_id, create_date)
VALUES (1, 'CLEAN', 'TEST', '  Mixed@Case.COM ', 1, NOW());
SELECT email FROM qa_customer WHERE last_name = 'TEST' AND first_name = 'CLEAN';
-- 4  error 1644 with your message
DELIMITER $$
CREATE TRIGGER qa_customer_check_active BEFORE UPDATE ON qa_customer
FOR EACH ROW
BEGIN
  IF NEW.active NOT IN (0, 1) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'active must be 0 or 1';
  END IF;
END$$
DELIMITER ;
UPDATE qa_customer SET active = 5 WHERE customer_id = 10;
-- 5
CREATE TABLE qa_customer_deleted LIKE qa_customer;
DELIMITER $$
CREATE TRIGGER qa_customer_archive AFTER DELETE ON qa_customer
FOR EACH ROW
BEGIN
  INSERT INTO qa_customer_deleted (customer_id, store_id, first_name, last_name, email,
                                   address_id, active, create_date)
  VALUES (OLD.customer_id, OLD.store_id, OLD.first_name, OLD.last_name, OLD.email,
          OLD.address_id, OLD.active, OLD.create_date);
END$$
DELIMITER ;
DELETE FROM qa_customer WHERE customer_id = 11;
SELECT customer_id FROM qa_customer_deleted;
-- 6  the trigger fires once per row: 3 audit rows. They live in the same
--    transaction, so ROLLBACK removes the audit rows too.
START TRANSACTION;
UPDATE qa_customer SET email = CONCAT('t', customer_id, '@example.org') WHERE customer_id IN (20, 21, 22);
SELECT COUNT(*) FROM qa_customer_audit;
ROLLBACK;
SELECT COUNT(*) FROM qa_customer_audit;
-- 7  Good: audit logging, normalising values. Bad: business workflows that
--    hide extra writes, logic that calls other tables heavily and slows every write.
```

---

### Day 44: Test data management, seeding, masking and cleanup

**Concept description**

A tester spends as much time preparing data as checking it. Good test data has four properties. It is **deterministic** (the same script always produces the same rows), **tagged** (every row can be recognised as yours, for example by a last name of QATEST, so cleanup removes only your rows), **idempotent** (running the seed twice leaves the same state, not duplicates) and **safe** (it contains no real personal data). **Seeding** means inserting known rows before a test. **Teardown** means removing them afterwards and proving the table is back to its baseline. **Masking** means copying realistic data while replacing personal fields (names, emails, phone numbers) with fake values, so production-like volume can be used without exposing real people. **Boundary data** is crafted on purpose: a value at the maximum length, a value one character too long, a NULL in an optional column, an apostrophe, accented letters. This day builds on INSERT (Day 35), DELETE (Day 37) and constraints and upserts (Day 38). All work happens in qa\_ tables.

**How we will learn it**

1. Create an empty qa\_seed\_customer table and seed five tagged customers.
2. Make the seed idempotent with a UNIQUE key and an upsert, then run it twice.
3. Add boundary rows and read the error when a value is one character too long.
4. Build a masked copy of the real customer table and prove no real name or email survived.
5. Tear down only the tagged rows and prove the counts.

**Practice questions**

1. (Easy) Create qa\_seed\_customer as an empty copy of customer. Insert five customers with first names QA\_01 to QA\_05, last name QATEST, emails qa01@example.test to qa05@example.test, store 1, address 5, active 1 and create\_date 2005-08-01. Verify the tagged row count is 5.
2. (Medium) Make the seed idempotent: add a UNIQUE key on email, then run the same five-row insert again as an upsert. Verify the count is still 5.
3. (Medium) Add boundary rows: a first name of exactly 45 characters, a first name containing an apostrophe, and a customer with a NULL email. Then try a 46-character first name and record the error.
4. (Medium) Create qa\_masked\_customer from the real customer table, keeping customer\_id, store\_id, address\_id, active and create\_date but replacing first name, last name and email with generated fake values. Prove the row count is 599 and that no real last name or email appears in the copy.
5. (Medium) Produce a stable pseudonymous token for each real email with SHA2 and a fixed salt text, and prove that the same input always gives the same 64-character token.
6. (Hard) Tear down: preview the tagged rows, delete only rows whose last name is QATEST, and prove that zero tagged rows remain and that qa\_masked\_customer is untouched.
7. (Hard) Write one reset script (drop, recreate, seed) that you can run any number of times. Run it twice and show that the row count and a checksum of the data are identical both times.

**Answers**

```sql
-- 1
DROP TABLE IF EXISTS qa_seed_customer;
CREATE TABLE qa_seed_customer LIKE customer;
INSERT INTO qa_seed_customer
  (store_id, first_name, last_name, email, address_id, active, create_date) VALUES
  (1, 'QA_01', 'QATEST', 'qa01@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_02', 'QATEST', 'qa02@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_03', 'QATEST', 'qa03@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_04', 'QATEST', 'qa04@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_05', 'QATEST', 'qa05@example.test', 5, 1, '2005-08-01 00:00:00');
SELECT COUNT(*) FROM qa_seed_customer WHERE last_name = 'QATEST';   -- 5
-- 2  the UNIQUE key makes a repeat insert update the existing row instead of adding one
ALTER TABLE qa_seed_customer ADD UNIQUE KEY uq_qa_email (email);
INSERT INTO qa_seed_customer
  (store_id, first_name, last_name, email, address_id, active, create_date) VALUES
  (1, 'QA_01', 'QATEST', 'qa01@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_02', 'QATEST', 'qa02@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_03', 'QATEST', 'qa03@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_04', 'QATEST', 'qa04@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_05', 'QATEST', 'qa05@example.test', 5, 1, '2005-08-01 00:00:00')
AS new
ON DUPLICATE KEY UPDATE first_name = new.first_name, active = new.active;
SELECT COUNT(*) FROM qa_seed_customer WHERE last_name = 'QATEST';   -- still 5
-- note: InnoDB may skip AUTO_INCREMENT ids on a duplicate, so never assert on exact id values
-- 3
INSERT INTO qa_seed_customer
  (store_id, first_name, last_name, email, address_id, active, create_date) VALUES
  (1, CONCAT('QA_', REPEAT('A', 42)), 'QATEST', 'qa_max_len@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_O''Brien',                  'QATEST', 'qa_apostrophe@example.test', 5, 1, '2005-08-01 00:00:00'),
  (2, 'QA_NoEmail',                   'QATEST', NULL,                         5, 0, '2005-08-01 00:00:00');
SELECT CHAR_LENGTH(first_name) FROM qa_seed_customer
WHERE email = 'qa_max_len@example.test';                              -- 45
-- one character too long: error 1406 Data too long for column 'first_name' (strict mode)
INSERT INTO qa_seed_customer
  (store_id, first_name, last_name, email, address_id, active, create_date)
VALUES (1, CONCAT('QA_', REPEAT('B', 43)), 'QATEST', 'qa_too_long@example.test', 5, 1, '2005-08-01 00:00:00');
-- 4  address_id still points at a real address, so a full masking job must mask address data too
DROP TABLE IF EXISTS qa_masked_customer;
CREATE TABLE qa_masked_customer LIKE customer;
INSERT INTO qa_masked_customer
  (customer_id, store_id, first_name, last_name, email, address_id, active, create_date)
SELECT customer_id, store_id, CONCAT('First', customer_id), CONCAT('Last', customer_id),
       CONCAT('user', customer_id, '@example.test'), address_id, active, create_date
FROM customer;
SELECT COUNT(*) FROM qa_masked_customer;                              -- 599
SELECT COUNT(*) FROM qa_masked_customer m
JOIN customer c ON c.email = m.email OR c.last_name = m.last_name;    -- 0
-- 5
SELECT customer_id,
       SHA2(CONCAT('qa-salt:', email), 256) AS token,
       CHAR_LENGTH(SHA2(CONCAT('qa-salt:', email), 256)) AS token_length
FROM customer ORDER BY customer_id LIMIT 3;                           -- token_length 64
SELECT SHA2('qa-salt:a@example.test', 256) = SHA2('qa-salt:a@example.test', 256) AS same_token;  -- 1
-- 6  preview first, then delete, then prove
SELECT customer_id, first_name FROM qa_seed_customer WHERE last_name = 'QATEST';   -- 8 rows
DELETE FROM qa_seed_customer WHERE last_name = 'QATEST';
SELECT ROW_COUNT();                                                    -- 8 (read it right after the DELETE)
SELECT COUNT(*) FROM qa_seed_customer WHERE last_name = 'QATEST';     -- 0
SELECT COUNT(*) FROM qa_masked_customer;                              -- still 599
-- 7  run the whole block twice; both results must be identical
DROP TABLE IF EXISTS qa_seed_customer;
CREATE TABLE qa_seed_customer LIKE customer;
ALTER TABLE qa_seed_customer ADD UNIQUE KEY uq_qa_email (email);
INSERT INTO qa_seed_customer
  (store_id, first_name, last_name, email, address_id, active, create_date) VALUES
  (1, 'QA_01', 'QATEST', 'qa01@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_02', 'QATEST', 'qa02@example.test', 5, 1, '2005-08-01 00:00:00'),
  (1, 'QA_03', 'QATEST', 'qa03@example.test', 5, 1, '2005-08-01 00:00:00');
SELECT COUNT(*) AS n,
       SUM(CRC32(CONCAT_WS('|', first_name, last_name, email, store_id))) AS checksum
FROM qa_seed_customer;
```

---

## Module 8: Performance, design, APIs and security

### Day 45: Indexes

**Concept description**

Without help, finding rows means reading the whole table (a **full table scan**). An **index** is a separate, sorted structure (in MySQL, a B-tree) that lets the database jump straight to matching rows, like the index of a book. In InnoDB the primary key is the **clustered index**: the table itself is stored in primary-key order. Other indexes are **secondary indexes**. A **composite index** covers several columns and follows the **leftmost prefix rule**: an index on (status, created\_at) helps queries that filter on status, or on status and created\_at, but not on created\_at alone. A **covering index** contains every column the query needs, so the table is not read at all. Indexes cost disk space and slow down INSERT, UPDATE and DELETE, because each index must be maintained, so add them for real query patterns, not for every column.

**How we will learn it**

1. See the indexes that already exist with `SHOW INDEX FROM table`.
2. Build a 100,000-row practice table so differences are visible.
3. Predict which queries are fast, then check in Day 46 with EXPLAIN.
4. Create and drop an index.
5. Compare insert time with and without extra indexes.

```sql
CREATE TABLE qa_big (
  id INT AUTO_INCREMENT PRIMARY KEY, email VARCHAR(100), status VARCHAR(10), created_at DATETIME);
SET SESSION cte_max_recursion_depth = 200000;
INSERT INTO qa_big (email, status, created_at)
WITH RECURSIVE n AS (SELECT 1 AS i UNION ALL SELECT i + 1 FROM n WHERE i < 100000)
SELECT CONCAT('user', i, '@test.com'), IF(i % 3 = 0, 'inactive', 'active'),
       DATE_ADD('2025-01-01', INTERVAL (i % 365) DAY)
FROM n;
```

**Practice questions**

1. (Easy) Show the indexes on rental and payment. Why are the foreign key columns indexed?
2. (Easy) Create qa\_big with the statements above and confirm 100,000 rows.
3. (Medium) Predict which is fastest and which slowest: lookup by id, lookup by email, filter by status.
4. (Medium) Which composite index would help `WHERE status = 'active' AND created_at >= '2025-03-01'`, and in what column order?
5. (Easy) Create an index on email, list the indexes, then drop it.
6. (Medium) Should you index payment.amount? Argue both sides.
7. (Hard) Create two copies of qa\_big, one with five extra indexes, load both with 100,000 rows and compare the load times.

**Answers**

```sql
-- 1  foreign keys need an index so the database can check and join quickly
SHOW INDEX FROM rental;
SHOW INDEX FROM payment;
-- 2
SELECT COUNT(*) FROM qa_big;
-- 3  fastest: id (primary key, direct). Slowest: email with no index (full scan).
--    status helps little: only two values, so an index barely narrows the rows.
SELECT * FROM qa_big WHERE id = 5000;
SELECT * FROM qa_big WHERE email = 'user5000@test.com';
SELECT COUNT(*) FROM qa_big WHERE status = 'inactive';
-- 4  equality column first, range column second
CREATE INDEX idx_status_created ON qa_big (status, created_at);
-- 5
CREATE INDEX idx_qa_big_email ON qa_big (email);
SHOW INDEX FROM qa_big;
DROP INDEX idx_qa_big_email ON qa_big;
-- 6  Against: few distinct values and often scanned in bulk, so little gain, plus write
--    cost. For: range queries on amount that return a small share of rows benefit.
-- 7
CREATE TABLE qa_big_noidx LIKE qa_big;
CREATE TABLE qa_big_idx LIKE qa_big;
ALTER TABLE qa_big_idx ADD INDEX i1 (email), ADD INDEX i2 (status), ADD INDEX i3 (created_at),
  ADD INDEX i4 (status, created_at), ADD INDEX i5 (email, status);
INSERT INTO qa_big_noidx (email, status, created_at) SELECT email, status, created_at FROM qa_big;
INSERT INTO qa_big_idx (email, status, created_at) SELECT email, status, created_at FROM qa_big;
-- compare the durations your client reports: the indexed table loads more slowly
```

---

### Day 46: EXPLAIN and query optimization

**Concept description**

**EXPLAIN** shows how MySQL plans to run a query without running it. Key columns: **type** (how rows are found, best to worst: const, eq\_ref, ref, range, index, ALL, where ALL means full scan), **key** (the index chosen), **rows** (estimated rows to examine) and **Extra** (notes such as Using index for a covering index, Using filesort and Using temporary for extra work). `EXPLAIN ANALYZE` (8.0.18 and newer) actually runs the query and reports real times. Habits that quietly defeat indexes: wrapping the column in a function (`DATE(col) = ...`, `LOWER(col) = ...`), a leading wildcard (`LIKE '%abc'`), comparing a column to a value of another type (implicit conversion), and `SELECT *` when you need two columns. The routine is: measure, read the plan, change one thing, measure again.

**How we will learn it**

1. Run EXPLAIN on a lookup before and after creating an index.
2. Rewrite a function-wrapped condition as a range and compare the plans.
3. Compare LIKE with a leading and a trailing wildcard.
4. Cause an implicit conversion and see the plan change.
5. Build a covering index and read Using index.

**Practice questions**

1. (Easy) EXPLAIN a lookup by email on qa\_big, add an index, and EXPLAIN again. What changes in type, key and rows?
2. (Medium) For a status equality plus created\_at range filter, why is (status, created\_at) a better index than (created\_at, status)?
3. (Medium) Compare `WHERE DATE(created_at) = '2025-03-01'` with the range form. Which can use an index on created\_at?
4. (Medium) Compare `LOWER(email) = ...`, `LIKE '%abc'` and `LIKE 'user50%'`. Which use an index?
5. (Medium) What happens to the plan for `WHERE email = 123`?
6. (Hard) Create a covering index for a query on status and created\_at only, and find the Extra note that proves it.
7. (Medium) EXPLAIN a Sakila query joining film, inventory and rental. Read the join order.
8. (Medium) Run EXPLAIN ANALYZE on a count by status and read the actual time.

**Answers**

```sql
-- 1  before: type ALL, key NULL, rows about 100000. After: type ref, key set, rows 1.
EXPLAIN SELECT * FROM qa_big WHERE email = 'user5000@test.com';
CREATE INDEX idx_qa_big_email ON qa_big (email);
EXPLAIN SELECT * FROM qa_big WHERE email = 'user5000@test.com';
-- 2  the equality column goes first so the index narrows to one status, then the
--    range is a contiguous slice; the reverse order cannot narrow by status first.
EXPLAIN SELECT * FROM qa_big WHERE status = 'active' AND created_at >= '2025-03-01';
-- 3  the function hides the column, so the first cannot use an index; the range can
CREATE INDEX idx_qa_big_created ON qa_big (created_at);
EXPLAIN SELECT * FROM qa_big WHERE DATE(created_at) = '2025-03-01';
EXPLAIN SELECT * FROM qa_big WHERE created_at >= '2025-03-01' AND created_at < '2025-03-02';
-- 4  LOWER(email) scans (the default collation is already case-insensitive, so
--    plain equality is enough); a leading wildcard scans; a trailing wildcard uses the index
EXPLAIN SELECT * FROM qa_big WHERE LOWER(email) = 'user5000@test.com';
EXPLAIN SELECT * FROM qa_big WHERE email LIKE '%abc';
EXPLAIN SELECT * FROM qa_big WHERE email LIKE 'user50%';
-- 5  the text column is converted to a number row by row, so the index is not used
EXPLAIN SELECT * FROM qa_big WHERE email = 123;
-- 6  Extra shows Using index
CREATE INDEX idx_status_created ON qa_big (status, created_at);
EXPLAIN SELECT status, created_at FROM qa_big
WHERE status = 'active' AND created_at >= '2025-03-01';
-- 7  read the rows from top to bottom: that is the order the tables are joined
EXPLAIN SELECT f.title, r.rental_date
FROM film f JOIN inventory i ON i.film_id = f.film_id
JOIN rental r ON r.inventory_id = i.inventory_id
WHERE f.film_id = 1;
-- 8
EXPLAIN ANALYZE SELECT COUNT(*) FROM qa_big WHERE status = 'inactive';
```

---

### Day 47: Normalization and table design

**Concept description**

**Normalization** is organising tables so each fact is stored once. **First normal form (1NF)**: every cell holds one value (no lists in a cell). **Second normal form (2NF)**: every non-key column depends on the whole key, not just part of it. **Third normal form (3NF)**: non-key columns depend only on the key, not on each other. Without it you get **anomalies**: an *update anomaly* (change a city in one row and forget another), an *insert anomaly* (cannot record a customer until they order) and a *delete anomaly* (deleting the last order loses the customer). The usual fix is separate tables linked by foreign keys, and a **bridge table** for many-to-many links. **Denormalization** (deliberately repeating data) is sometimes right for reporting speed, but it is a choice with a cost.

**How we will learn it**

1. Spot 1NF violations in Sakila.
2. Load a small flat table and cause an update anomaly on purpose.
3. Split it into customers, products, orders and order items.
4. Migrate the data with INSERT ... SELECT and prove nothing was lost.

**Practice questions**

1. (Medium) film.special\_features is a SET column. Why does it break 1NF, and how would you model it instead?
2. (Medium) Create qa\_flat\_orders with six rows, change one customer's city in only one row, and show the inconsistency.
3. (Hard) Design normalized tables for customers, products, orders and order items.
4. (Hard) Fix the inconsistency, then migrate the flat data into the new tables.
5. (Hard) Rebuild the flat rows with joins and prove with EXCEPT, in both directions, that nothing was lost or invented.
6. (Medium) Name the bridge tables in Sakila and say why film\_text is a deliberate denormalization.

**Answers**

```sql
-- 1  one cell holds several values. Use a lookup table plus a bridge table.
CREATE TABLE qa_feature (feature_id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(30) NOT NULL UNIQUE);
CREATE TABLE qa_film_feature (film_id SMALLINT UNSIGNED NOT NULL, feature_id INT NOT NULL,
  PRIMARY KEY (film_id, feature_id));
-- 2
CREATE TABLE qa_flat_orders (order_id INT, customer_name VARCHAR(30), customer_city VARCHAR(30),
  product_name VARCHAR(30), product_price DECIMAL(6,2), qty INT);
INSERT INTO qa_flat_orders VALUES
 (1,'Asha','Pune','Pen',2.00,10), (1,'Asha','Pune','Book',9.50,1),
 (2,'Ravi','Delhi','Pen',2.00,5), (3,'Asha','Pune','Pen',2.00,2),
 (4,'Meera','Goa','Book',9.50,3), (5,'Ravi','Delhi','Book',9.50,1);
UPDATE qa_flat_orders SET customer_city = 'Mumbai' WHERE order_id = 1 AND product_name = 'Pen';
SELECT DISTINCT customer_name, customer_city FROM qa_flat_orders WHERE customer_name = 'Asha';  -- two cities
-- 3
CREATE TABLE qa_customers (customer_id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(30) NOT NULL, city VARCHAR(30));
CREATE TABLE qa_products (product_id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(30) NOT NULL UNIQUE,
  price DECIMAL(6,2) NOT NULL);
CREATE TABLE qa_orders2 (order_id INT PRIMARY KEY, customer_id INT NOT NULL,
  FOREIGN KEY (customer_id) REFERENCES qa_customers(customer_id));
CREATE TABLE qa_order_items (order_id INT NOT NULL, product_id INT NOT NULL, qty INT NOT NULL,
  PRIMARY KEY (order_id, product_id),
  FOREIGN KEY (order_id) REFERENCES qa_orders2(order_id),
  FOREIGN KEY (product_id) REFERENCES qa_products(product_id));
-- 4
UPDATE qa_flat_orders SET customer_city = 'Pune' WHERE customer_name = 'Asha';
INSERT INTO qa_customers (name, city) SELECT DISTINCT customer_name, customer_city FROM qa_flat_orders;
INSERT INTO qa_products (name, price) SELECT DISTINCT product_name, product_price FROM qa_flat_orders;
INSERT INTO qa_orders2 (order_id, customer_id)
SELECT DISTINCT f.order_id, c.customer_id FROM qa_flat_orders f JOIN qa_customers c ON c.name = f.customer_name;
INSERT INTO qa_order_items (order_id, product_id, qty)
SELECT f.order_id, p.product_id, f.qty FROM qa_flat_orders f JOIN qa_products p ON p.name = f.product_name;
-- 5  both queries must return no rows
SELECT o.order_id, c.name, c.city, p.name, p.price, i.qty
FROM qa_order_items i JOIN qa_orders2 o ON o.order_id = i.order_id
JOIN qa_customers c ON c.customer_id = o.customer_id JOIN qa_products p ON p.product_id = i.product_id
EXCEPT SELECT * FROM qa_flat_orders;
SELECT * FROM qa_flat_orders
EXCEPT SELECT o.order_id, c.name, c.city, p.name, p.price, i.qty
FROM qa_order_items i JOIN qa_orders2 o ON o.order_id = i.order_id
JOIN qa_customers c ON c.customer_id = o.customer_id JOIN qa_products p ON p.product_id = i.product_id;
-- 6  film_actor and film_category are bridge tables (composite primary keys make each
--    pair unique). film_text repeats title and description on purpose for full-text
--    search, kept in step by triggers.
```

---

### Day 48: JSON in MySQL

**Concept description**

The **JSON** column type stores structured, flexible documents, validated when stored. `->` extracts a value keeping JSON quotes, and `->>` extracts it as plain text (it is shorthand for JSON\_UNQUOTE of JSON\_EXTRACT). Paths start with `$`: `$.user`, `$.items[0].qty`. Useful functions: **JSON\_TYPE**, **JSON\_CONTAINS\_PATH** (does a key exist?), **JSON\_TABLE** (turn an array into rows), **JSON\_SET** and **JSON\_REMOVE** (edit in place), **JSON\_ARRAYAGG** and **JSON\_OBJECT** (build JSON from rows). A key that is missing, a key set to JSON null and an empty string are three different states, which matters when testing. JSON cannot be indexed directly, but a **generated column** can expose one value and carry an index. Use JSON for genuinely variable data; use normal columns for anything you filter, join or count constantly.

**How we will learn it**

1. Create a table with a JSON column and four varied documents.
2. Extract values with `->` and `->>` and note the quoting.
3. Distinguish a missing key, a JSON null and an empty string.
4. Expand an array with JSON\_TABLE and edit with JSON\_SET.
5. Index one extracted value with a generated column.

**Practice questions**

1. (Easy) Create qa\_events and insert four documents (given in the answers).
2. (Easy) Extract user and total with `->` and with `->>`. What differs?
3. (Medium) Find events whose total is above 10.
4. (Medium) Tell apart events where coupon is missing, JSON null, or an empty string.
5. (Hard) Expand every item into rows with sku and qty using JSON\_TABLE.
6. (Medium) Change the first item's quantity in event 1 to 3, then remove its coupon.
7. (Medium) Build, for films 1 to 5, a JSON array of actor names per film.
8. (Hard) Add an indexed generated column for the user name.
9. (Medium) When would you keep special\_features as it is, and when would you move it to columns or tables?

**Answers**

```sql
-- 1
CREATE TABLE qa_events (event_id INT AUTO_INCREMENT PRIMARY KEY, payload JSON NOT NULL);
INSERT INTO qa_events (payload) VALUES
 ('{"user":"asha","total":12.5,"coupon":"SAVE5","items":[{"sku":"pen","qty":2},{"sku":"book","qty":1}]}'),
 ('{"user":"ravi","total":8,"coupon":null,"items":[{"sku":"pen","qty":5}]}'),
 ('{"user":"meera","total":30,"items":[{"sku":"book","qty":3}]}'),
 ('{"user":"john","total":4.25,"coupon":"","items":[]}');
-- 2  -> keeps the JSON quotes ("asha"); ->> returns plain text (asha)
SELECT payload->'$.user' AS quoted, payload->>'$.user' AS user_name, payload->>'$.total' AS total
FROM qa_events;
-- 3
SELECT event_id FROM qa_events WHERE CAST(payload->>'$.total' AS DECIMAL(10,2)) > 10;
-- 4  missing: has_key 0 and type NULL. JSON null: has_key 1 and type NULL (text). Empty string: STRING.
SELECT event_id, JSON_CONTAINS_PATH(payload, 'one', '$.coupon') AS has_key,
       JSON_TYPE(payload->'$.coupon') AS coupon_type
FROM qa_events;
-- 5
SELECT e.event_id, jt.sku, jt.qty
FROM qa_events e,
     JSON_TABLE(e.payload, '$.items[*]' COLUMNS (sku VARCHAR(20) PATH '$.sku', qty INT PATH '$.qty')) AS jt;
-- 6
UPDATE qa_events SET payload = JSON_SET(payload, '$.items[0].qty', 3) WHERE event_id = 1;
UPDATE qa_events SET payload = JSON_REMOVE(payload, '$.coupon') WHERE event_id = 1;
-- 7
SELECT f.film_id, f.title, JSON_ARRAYAGG(CONCAT(a.first_name, ' ', a.last_name)) AS actors
FROM film f JOIN film_actor fa ON fa.film_id = f.film_id JOIN actor a ON a.actor_id = fa.actor_id
WHERE f.film_id <= 5 GROUP BY f.film_id, f.title;
-- 8
ALTER TABLE qa_events
  ADD COLUMN user_name VARCHAR(30) GENERATED ALWAYS AS (payload->>'$.user') STORED,
  ADD INDEX idx_user (user_name);
-- 9  keep a SET or JSON value for display-only lists you never filter on. Move it to
--    tables when you need to search, count or join by each value.
```

---

### Day 49: Validating API and UI results against the database

**Concept description**

Much of a QA engineer's SQL is a **cross-check**: the API or screen says one thing, the database should say the same. The method is always the same. Take the API response (a JSON document), build the **expected** values from the database with SQL, then compare field by field and list only the differences. This builds on JSON (Day 48), joins (Day 14) and EXCEPT (Day 19). MySQL's JSON\_TABLE turns a JSON array into ordinary rows, so a response becomes a table you can compare with EXCEPT. Watch for the classic mismatches: a missing key, an extra key, a number sent as a string (`"1"` versus `1`), a key present but set to JSON null, rounding (4.99 versus 5), a different date format or time zone, a different array order, a duplicated item, and counts that disagree. Paging adds its own defects: with LIMIT and OFFSET, a page order that is not unique can repeat or skip rows between pages. Note that the `->` operator works only on columns, so for a payload held in a variable use JSON\_EXTRACT and JSON\_UNQUOTE.

**How we will learn it**

1. Store a sample response in a variable and read fields from it.
2. Build the expected JSON for the same customer from the database.
3. Compare the response to the database field by field with JSON\_TABLE.
4. Compare a list response with EXCEPT in both directions, with one planted error.
5. Check types, nulls and missing keys with JSON\_TYPE and JSON\_CONTAINS\_PATH.
6. Verify paging for gaps, overlaps and a short last page.

**Practice questions**

1. (Easy) Put this response in a variable, then read the first name, last name and email out of it: `{"customer_id":1,"first_name":"MARY","last_name":"SMITH","email":"MARY.SMITH@sakilacustomer.org","active":1,"store_id":1}`.
2. (Easy) Build the expected JSON for customer 1 from the database with JSON\_OBJECT, and test whether it equals the response.
3. (Medium) Compare the response to the customer table field by field, returning one row with a pass flag (1 or 0) per field.
4. (Medium) Build a list response of customer 1's payments (payment\_id and amount), plant one wrong amount of 99.99 in the third item, then list every item that differs from the database in either direction, and compare item counts.
5. (Medium) For the document `{"customer_id":"1","active":true,"email":null}`, report the JSON type of each field, and test whether a store\_id key exists.
6. (Hard) The customer list API returns 20 customers per page ordered by customer\_id. Prove that pages 1 to 3 have no duplicates and no gaps, then work out the number of pages for all 599 customers and the size of the last page.
7. (Medium) Write a checklist of ten things you verify whenever an API returns data that comes from a database.

**Answers**

```sql
-- 1
SET @api = '{"customer_id":1,"first_name":"MARY","last_name":"SMITH","email":"MARY.SMITH@sakilacustomer.org","active":1,"store_id":1}';
SELECT JSON_UNQUOTE(JSON_EXTRACT(@api, '$.first_name')) AS first_name,
       JSON_UNQUOTE(JSON_EXTRACT(@api, '$.last_name'))  AS last_name,
       JSON_UNQUOTE(JSON_EXTRACT(@api, '$.email'))      AS email;
-- 2  JSON compares by content, so key order does not matter; a string "1" would not equal a number 1
SELECT CAST(@api AS JSON) = (
         SELECT JSON_OBJECT('customer_id', customer_id, 'first_name', first_name,
                            'last_name', last_name, 'email', email,
                            'active', active, 'store_id', store_id)
         FROM customer WHERE customer_id = 1) AS payload_matches;      -- 1
-- 3  field by field, so a failure tells you which field is wrong
SELECT c.customer_id,
       a.first_name = c.first_name AS first_ok,
       a.last_name  = c.last_name  AS last_ok,
       a.email      = c.email      AS email_ok,
       a.active     = c.active     AS active_ok,
       a.store_id   = c.store_id   AS store_ok
FROM JSON_TABLE(@api, '$' COLUMNS (
       customer_id INT PATH '$.customer_id',
       first_name VARCHAR(45) PATH '$.first_name',
       last_name  VARCHAR(45) PATH '$.last_name',
       email      VARCHAR(50) PATH '$.email',
       active     INT PATH '$.active',
       store_id   INT PATH '$.store_id')) a
JOIN customer c ON c.customer_id = a.customer_id;
-- 4  the response is built from the database, then one item is corrupted on purpose
SET @list = (SELECT JSON_ARRAYAGG(JSON_OBJECT('payment_id', payment_id, 'amount', amount))
             FROM payment WHERE customer_id = 1);
SET @bad = JSON_SET(@list, '$[2].amount', 99.99);
SELECT payment_id, amount
FROM JSON_TABLE(@bad, '$[*]' COLUMNS (
       payment_id INT PATH '$.payment_id', amount DECIMAL(5,2) PATH '$.amount')) a
EXCEPT
SELECT payment_id, amount FROM payment WHERE customer_id = 1;           -- 1 row: the 99.99 item
SELECT payment_id, amount FROM payment WHERE customer_id = 1
EXCEPT
SELECT payment_id, amount
FROM JSON_TABLE(@bad, '$[*]' COLUMNS (
       payment_id INT PATH '$.payment_id', amount DECIMAL(5,2) PATH '$.amount')) a;  -- 1 row: the true item
SELECT JSON_LENGTH(@bad) AS api_items, (SELECT COUNT(*) FROM payment WHERE customer_id = 1) AS db_rows;
-- 5
SET @t = '{"customer_id":"1","active":true,"email":null}';
SELECT JSON_TYPE(JSON_EXTRACT(@t, '$.customer_id')) AS id_type,       -- STRING (should be INTEGER)
       JSON_TYPE(JSON_EXTRACT(@t, '$.active'))      AS active_type,   -- BOOLEAN
       JSON_TYPE(JSON_EXTRACT(@t, '$.email'))       AS email_type,    -- NULL (key present, value null)
       JSON_CONTAINS_PATH(@t, 'one', '$.store_id')  AS has_store_id;  -- 0 (key missing)
-- 6  a unique ORDER BY column makes every page stable
SELECT customer_id, COUNT(*) AS times_seen FROM (
  (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 20 OFFSET 0)
  UNION ALL (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 20 OFFSET 20)
  UNION ALL (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 20 OFFSET 40)) p
GROUP BY customer_id HAVING COUNT(*) > 1;                               -- zero rows: no overlap
SELECT COUNT(*), MIN(customer_id), MAX(customer_id) FROM (
  (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 20 OFFSET 0)
  UNION ALL (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 20 OFFSET 20)
  UNION ALL (SELECT customer_id FROM customer ORDER BY customer_id LIMIT 20 OFFSET 40)) p;  -- 60, 1, 60: no gap
SELECT CEIL(COUNT(*) / 20) AS pages FROM customer;                      -- 30
SELECT COUNT(*) AS last_page_rows FROM (
  SELECT customer_id FROM customer ORDER BY customer_id LIMIT 20 OFFSET 580) x;   -- 19
-- 7  checklist (write it in your own words):
--    1 status and shape: expected keys present, no extra keys
--    2 types: numbers are numbers, ids are not strings
--    3 nulls: null versus missing versus empty string
--    4 values equal the database row, field by field
--    5 rounding and currency format
--    6 dates: format and time zone
--    7 ordering: stable, and the same as documented
--    8 paging: no overlap, no gap, correct last page and total count
--    9 no private fields leaked (password hashes, internal ids, notes)
--   10 side effects: rows created, changed or deleted match the action, and nothing else changed
```

---

### Day 50: SQL injection, what a tester checks in the database layer

**Concept description**

**SQL injection** happens when text typed by a user is glued into a SQL statement, so the database reads it as code instead of as data. A name such as `x' OR '1'='1` can then change which rows a query returns. QA engineers test for it because the symptoms are visible without any special tools: wrong rows returned, a database error shown on screen, or a page that breaks on a normal apostrophe as in O'Brien. The defence is **parameterised queries** (also called prepared statements): the SQL text is sent first with `?` placeholders, the values are sent separately, and a value can never become code. Other checks: error messages must not reveal SQL or table names, the application's database account should have **least privilege** (only the rights it needs), and wildcard characters in LIKE searches must be handled on purpose. Today you recognise the defect and verify the defence on your own qa\_ tables, using MySQL's PREPARE and EXECUTE. Practise only on systems you own or are explicitly authorised to test. This day uses string functions (Day 27) and CREATE TABLE and INSERT (Day 35).

**How we will learn it**

1. Create a small qa\_login table with hashed passwords.
2. Build a query by string concatenation, run it with a normal name, then with a hostile one, and see the extra rows.
3. Run the same inputs through a parameterised query and see the difference.
4. Test the apostrophe case with both versions.
5. Run a table of nasty inputs through the safe comparison and through LIKE, and spot the wildcard problem.
6. Review the account's privileges and write a short test checklist.

**Practice questions**

1. (Easy) Create qa\_login with user\_id, username, pass\_hash (SHA2 of a test password) and role. Insert alice and bob as role user and admin as role admin. Verify there are 3 rows.
2. (Medium) Simulate an unsafe application query: build the SQL text for `username = '<input>'` by concatenation and run it with the input alice, then with the input `x' OR '1'='1`. How many rows does each return, and which one is wrong?
3. (Medium) Run the same two inputs through a parameterised version. How many rows does each return now?
4. (Medium) Insert a user named o'brien. Look up o'brien with both versions. Which one breaks, and what does that tell a tester even though no data leaked?
5. (Medium) Create qa\_injection\_inputs with at least ten test inputs (a normal name as a control, a single quote, a double quote, the tautology, a comment marker, a semicolon followed by another statement, a 255-character string, an empty string, NULL, an accented name, and the percent sign). Show how many users each input matches using a plain equality comparison, then using LIKE.
6. (Hard) Show the privileges of the account you are connected as. Name five privileges an application account should not have.
7. (Medium) Write a six-line checklist for testing one search or login feature for injection problems.

**Answers**

```sql
-- 1
DROP TABLE IF EXISTS qa_login;
CREATE TABLE qa_login (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(30) NOT NULL,
  pass_hash CHAR(64) NOT NULL,
  role VARCHAR(10) NOT NULL);
INSERT INTO qa_login (username, pass_hash, role) VALUES
  ('alice', SHA2('alice-pw', 256), 'user'),
  ('bob',   SHA2('bob-pw', 256),   'user'),
  ('admin', SHA2('admin-pw', 256), 'admin');
SELECT COUNT(*) FROM qa_login;                                          -- 3
-- 2  UNSAFE: the input becomes part of the SQL text
SET @name = 'alice';
SET @sql = CONCAT('SELECT user_id, username FROM qa_login WHERE username = ''', @name, '''');
PREPARE unsafe_stmt FROM @sql;
EXECUTE unsafe_stmt;                                                    -- 1 row: correct
SET @name = 'x'' OR ''1''=''1';
SET @sql = CONCAT('SELECT user_id, username FROM qa_login WHERE username = ''', @name, '''');
PREPARE unsafe_stmt FROM @sql;
EXECUTE unsafe_stmt;                                                    -- 3 rows: the defect (expected 0)
SELECT @sql;                                                            -- read the final SQL text
DEALLOCATE PREPARE unsafe_stmt;
-- 3  SAFE: the value is bound, never parsed as SQL
PREPARE safe_stmt FROM 'SELECT user_id, username FROM qa_login WHERE username = ?';
SET @name = 'alice';
EXECUTE safe_stmt USING @name;                                          -- 1 row
SET @name = 'x'' OR ''1''=''1';
EXECUTE safe_stmt USING @name;                                          -- 0 rows: correct
-- 4
INSERT INTO qa_login (username, pass_hash, role) VALUES ('o''brien', SHA2('ob-pw', 256), 'user');
SET @name = 'o''brien';
EXECUTE safe_stmt USING @name;                                          -- 1 row
SET @sql = CONCAT('SELECT user_id, username FROM qa_login WHERE username = ''', @name, '''');
PREPARE unsafe_stmt FROM @sql;                                          -- error 1064 syntax error
-- an app that crashes on an apostrophe builds SQL by concatenation: report it as a defect
DEALLOCATE PREPARE safe_stmt;
-- 5
DROP TABLE IF EXISTS qa_injection_inputs;
CREATE TABLE qa_injection_inputs (id INT AUTO_INCREMENT PRIMARY KEY, label VARCHAR(30), input_text VARCHAR(300));
INSERT INTO qa_injection_inputs (label, input_text) VALUES
  ('control',        'alice'),
  ('single quote',   ''''),
  ('double quote',   '"'),
  ('tautology',      'x'' OR ''1''=''1'),
  ('comment marker', 'alice''--'),
  ('second statement', 'x''; DROP TABLE qa_login; --'),
  ('255 characters', REPEAT('A', 255)),
  ('empty',          ''),
  ('null',           NULL),
  ('accented',       'Zoë'),
  ('percent',        '%');
SELECT i.label, COUNT(l.user_id) AS matches_equals
FROM qa_injection_inputs i LEFT JOIN qa_login l ON l.username = i.input_text
GROUP BY i.id, i.label ORDER BY i.id;           -- control 1, every hostile input 0
SELECT i.label, COUNT(l.user_id) AS matches_like
FROM qa_injection_inputs i LEFT JOIN qa_login l ON l.username LIKE i.input_text
GROUP BY i.id, i.label ORDER BY i.id;           -- percent matches every user: a wildcard defect
-- 6
SHOW GRANTS FOR CURRENT_USER();
-- a local admin account usually has everything, which is why application tests must run as the
-- application's own account. An application account should not have: DROP, ALTER, CREATE USER,
-- FILE, SUPER (or SYSTEM_VARIABLES_ADMIN), or GRANT OPTION.
-- 7  checklist:
--    1 list the inputs: quote, double quote, tautology, comment marker, semicolon, long, empty, NULL, %, accented
--    2 submit each one in the field and compare table row counts and key rows before and after
--    3 confirm the page shows no SQL text, table names or stack traces in any error
--    4 confirm normal names with apostrophes and accents work and are stored correctly
--    5 confirm a search for % or _ does not return everything unless that is intended
--    6 in code review, confirm every query uses placeholders, and the app uses a least-privilege account
```

---

### Day 51: Data quality checks and reconciliation

**Concept description**

Every check you have written in this course has the same shape: **a query that returns zero rows or a zero count when the data is healthy**. Together they form an audit. Core checks: orphans (anti-joins, Day 17), duplicates (GROUP BY and HAVING, Day 11), impossible values (a return before a rental), NULLs where none should be, and range or format rules (regex, Day 28). **Reconciliation** compares two sources of the same truth: counts and sums per group, row by row with EXCEPT in both directions, or a **fingerprint** such as an MD5 of a concatenated key. A **snapshot** (a copy of a table made before a change) lets you list exactly what was added, removed or changed. A check is only trustworthy once you have proved it can fail, so plant a defect in a qa\_ table and watch it fire.

**How we will learn it**

1. Combine several checks into one pass or review summary.
2. Plant a defect in a qa\_ copy and prove the check catches it.
3. Take a snapshot, change data, and list added, removed and changed rows.
4. Compute a fingerprint and compare two tables.

**Practice questions**

1. (Medium) Build an audit summary of at least five checks, each showing check name, failing rows and PASS or REVIEW.
2. (Medium) Plant a rental whose return is before its rental date in qa\_rental and prove the check catches it. Then repair it.
3. (Hard) Snapshot qa\_customer, change one row, delete one and add one, then list removed or changed rows and added or changed rows.
4. (Hard) Create a fingerprint of qa\_customer that notices a one-character change, and compare with CHECKSUM TABLE.
5. (Hard) Reconcile qa\_payment with payment by counts, sums and row-level EXCEPT. Which differences are expected from earlier days?
6. (Medium) Find possible double submissions: the same customer, rental and amount paid more than once.

**Answers**

```sql
-- 1
WITH checks AS (
  SELECT 'return before rental' AS check_name, COUNT(*) AS failing_rows
    FROM rental WHERE return_date < rental_date
  UNION ALL SELECT 'non-positive payment amount', COUNT(*) FROM payment WHERE amount <= 0
  UNION ALL SELECT 'duplicate customer emails',
    COUNT(*) FROM (SELECT email FROM customer GROUP BY email HAVING COUNT(*) > 1) d
  UNION ALL SELECT 'rentals without a customer', COUNT(*) FROM rental r
    LEFT JOIN customer c ON c.customer_id = r.customer_id WHERE c.customer_id IS NULL
  UNION ALL SELECT 'films with no inventory', COUNT(*) FROM film f
    LEFT JOIN inventory i ON i.film_id = f.film_id WHERE i.inventory_id IS NULL)
SELECT check_name, failing_rows,
       CASE WHEN failing_rows = 0 THEN 'PASS' ELSE 'REVIEW' END AS status
FROM checks;
-- 2
UPDATE qa_rental SET return_date = rental_date - INTERVAL 1 DAY WHERE rental_id = 1;
SELECT COUNT(*) FROM qa_rental WHERE return_date < rental_date;   -- 1, so the check works
UPDATE qa_rental r JOIN rental o ON o.rental_id = r.rental_id
SET r.return_date = o.return_date WHERE r.rental_id = 1;
-- 3
CREATE TABLE qa_customer_before AS
SELECT customer_id, first_name, last_name, email, active FROM qa_customer;
UPDATE qa_customer SET email = 'snap_changed@example.org' WHERE customer_id = 30;
DELETE FROM qa_customer WHERE customer_id = 31;
INSERT INTO qa_customer (store_id, first_name, last_name, email, address_id, create_date)
VALUES (1, 'SNAP', 'NEW', 'snap.new@example.org', 1, NOW());
SELECT customer_id, first_name, last_name, email, active FROM qa_customer_before
EXCEPT SELECT customer_id, first_name, last_name, email, active FROM qa_customer;   -- removed or changed
SELECT customer_id, first_name, last_name, email, active FROM qa_customer
EXCEPT SELECT customer_id, first_name, last_name, email, active FROM qa_customer_before;   -- added or changed
-- 4  raise the limit, or GROUP_CONCAT silently truncates. COALESCE keeps NULL changes visible.
SET SESSION group_concat_max_len = 10000000;
SELECT MD5(GROUP_CONCAT(CONCAT_WS('|', customer_id, first_name, last_name,
                                 COALESCE(email, '<null>'), active) ORDER BY customer_id)) AS fingerprint
FROM qa_customer;
CHECKSUM TABLE qa_customer;
-- 5  expected differences: amounts raised on Day 36 and the customer you re-pointed
SELECT (SELECT COUNT(*) FROM payment) AS p_rows, (SELECT COUNT(*) FROM qa_payment) AS q_rows,
       (SELECT SUM(amount) FROM payment) AS p_sum, (SELECT SUM(amount) FROM qa_payment) AS q_sum;
SELECT payment_id, customer_id, rental_id, amount FROM qa_payment
EXCEPT SELECT payment_id, customer_id, rental_id, amount FROM payment;
-- 6
SELECT customer_id, rental_id, amount, COUNT(*) AS times_paid
FROM payment WHERE rental_id IS NOT NULL
GROUP BY customer_id, rental_id, amount HAVING COUNT(*) > 1;
```

---

### Day 52: Capstone A, verifying the rent-a-film workflow

**Concept description**

The final day is a tester's workflow. You act as a customer renting a film, then use SQL to verify each effect the system should have: a rental row, a payment row, a copy that is no longer in stock and a correct amount. Then you try to break the rules and record what the database does and does not protect. Because this writes to the real Sakila tables, **do everything inside one transaction and finish with ROLLBACK**. This is the only day where you touch original tables, and it is safe only because of the rollback. Sakila's own function `inventory_in_stock` tells you whether a copy is available, and `get_customer_balance` calculates what a customer owes.

**How we will learn it**

1. Record baseline counts and find an available copy of film 1 in store 1.
2. Open a transaction, create the rental and its payment.
3. Run verification queries after each step and compare with the expected values.
4. Try negative tests and write down every surprise as a finding.
5. Return the film, then ROLLBACK and prove the database is back to baseline.

**Practice questions**

1. (Easy) Record baseline counts for rental and payment, find an in-stock copy of film 1 in store 1, and check customer 1's balance.
2. (Medium) In a transaction, create a rental for customer 1 and a payment equal to the film's rental\_rate. Leave rental\_date and payment\_date out so Sakila's triggers fill them.
3. (Medium) Verify: the rental has a date and no return date; the copy is now out of stock; exactly one payment is linked; its amount equals the film's rental\_rate.
4. (Hard) Negative tests: rent the same copy again to customer 2 while it is out, rent for customer 99999, and insert a negative payment. Which does the database stop?
5. (Medium) Return the film safely and confirm the copy is back in stock.
6. (Medium) ROLLBACK and prove counts equal the baseline. Does AUTO\_INCREMENT roll back?
7. (Hard) Write your findings as three short bug-report lines: what you did, what you expected, what happened.

**Answers**

```sql
-- 1
SELECT COUNT(*) AS rentals FROM rental;
SELECT COUNT(*) AS payments FROM payment;
SET @inv = (SELECT inventory_id FROM inventory
            WHERE film_id = 1 AND store_id = 1 AND inventory_in_stock(inventory_id) LIMIT 1);
SELECT @inv;
SELECT get_customer_balance(1, NOW());
-- 2  if your server reports error 1364 for the missing date, record that as a
--    finding and supply NOW() instead
START TRANSACTION;
INSERT INTO rental (inventory_id, customer_id, staff_id) VALUES (@inv, 1, 1);
SET @rid = LAST_INSERT_ID();
INSERT INTO payment (customer_id, staff_id, rental_id, amount)
VALUES (1, 1, @rid, (SELECT rental_rate FROM film WHERE film_id = 1));
-- 3  expect: a rental_date and NULL return_date; 0; 1; 1
SELECT rental_date, return_date FROM rental WHERE rental_id = @rid;
SELECT inventory_in_stock(@inv);
SELECT COUNT(*) FROM payment WHERE rental_id = @rid;
SELECT p.amount = f.rental_rate AS amount_matches
FROM payment p JOIN rental r ON r.rental_id = p.rental_id
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id WHERE r.rental_id = @rid;
-- 4  Typically: the foreign key stops customer 99999 (error 1452). The same copy can be
--    rented again while out, and a negative payment is accepted, because Sakila has
--    no rule against either. Those are findings, not your mistakes.
INSERT INTO rental (inventory_id, customer_id, staff_id) VALUES (@inv, 2, 1);
INSERT INTO rental (inventory_id, customer_id, staff_id) VALUES (@inv, 99999, 1);
INSERT INTO payment (customer_id, staff_id, rental_id, amount) VALUES (1, 1, @rid, -5.00);
-- 5  return the first rental only; ROW_COUNT() must be 1. If you rented the copy twice
--    in question 4, the copy stays out until the second rental is returned as well.
UPDATE rental SET return_date = NOW() WHERE rental_id = @rid AND return_date IS NULL;
SELECT ROW_COUNT();
SELECT inventory_in_stock(@inv);
-- 6  counts return to baseline. AUTO_INCREMENT counters do NOT roll back, so the
--    next ids skip numbers; that is normal.
ROLLBACK;
SELECT COUNT(*) FROM rental;
SELECT COUNT(*) FROM payment;
-- 7  example finding line:
--    Did: rented copy @inv to customer 2 while it was out for customer 1.
--    Expected: rejected (a copy cannot be in two places).
--    Happened: accepted; only a unique key on (rental_date, inventory_id, customer_id) exists.
```

---

## Module 9: Applied data testing and verification

This is the core QA module. It uses everything above to test data the way a QA engineer does: audits, validation, reconciliation, sandboxes, mutation testing, routine and trigger checks, and a full test suite. Three habits apply to every day: **predict** the row count or result shape before you run a query, **verify** it a second way (a plain COUNT, a direct SUM, or a different query form), and **log every mistake** in an error log (Day 71 shows how). Questions are tagged by difficulty in the same order as before. Each day ends with free resources and a pass mark you can use to decide whether to move on.

### Day 53: Join drill lab, fan-out, pairs and relational division

**Concept description**

This lab mixes the join ideas from Days 14 to 19 into realistic tester questions. The most important new idea is **fan-out**: when you join along a one-to-many link, a value on the 'one' side repeats once per matching row, so a SUM or COUNT inflates. The cure is to aggregate each branch to the level you need before joining, or to remove joins you do not need. The lab also practises pairs (self joins), 'at least one of everything' questions (**relational division**) and joins that must keep zero rows.

**How we will learn it**

1. Reproduce a fan-out on purpose so you recognise the symptom (a total larger than the real total).
2. Fix it by aggregating before joining.
3. Work the drill questions, predicting row counts first.

**Practice questions**

1. (Medium) A teammate adds one more JOIN and total revenue looks doubled. Reproduce this by joining payments to film\_actor, then show the correct total.
2. (Medium) Show revenue per category that is not inflated, by aggregating payments per film first.
3. (Medium) Show the top 10 pairs of actors by number of shared films.
4. (Medium) Show pairs of customers who live in the same city (use city\_id).
5. (Hard) Show customers who rented at least one film that customer 1 also rented.
6. (Medium) Show cities that have customers but no store.
7. (Hard) For each store, show the staff member who processed the highest total payments.
8. (Hard) Show actors who appear in both Action and Comedy films.
9. (Hard) Per country, show the number of customers and total revenue, including countries with no customers.
10. (Hard) Show Comedy films with at least one copy in store 2 that is not currently rented out.

**Answers**

```sql
-- 1  the first total is far too big: each payment repeats once per actor of the film
SELECT SUM(p.amount) FROM payment p
JOIN rental r ON r.rental_id = p.rental_id
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film_actor fa ON fa.film_id = i.film_id;
SELECT SUM(amount) FROM payment WHERE rental_id IS NOT NULL;   -- the true figure
-- 2
WITH film_rev AS (
  SELECT i.film_id, SUM(p.amount) AS revenue
  FROM payment p JOIN rental r ON r.rental_id = p.rental_id
  JOIN inventory i ON i.inventory_id = r.inventory_id GROUP BY i.film_id)
SELECT cat.name, SUM(fr.revenue) AS revenue
FROM film_rev fr JOIN film_category fc ON fc.film_id = fr.film_id
JOIN category cat ON cat.category_id = fc.category_id GROUP BY cat.name;
-- 3
SELECT fa1.actor_id AS actor_1, fa2.actor_id AS actor_2, COUNT(*) AS shared_films
FROM film_actor fa1 JOIN film_actor fa2
  ON fa2.film_id = fa1.film_id AND fa1.actor_id < fa2.actor_id
GROUP BY fa1.actor_id, fa2.actor_id
ORDER BY shared_films DESC, actor_1, actor_2 LIMIT 10;
-- 4
SELECT c1.customer_id, c2.customer_id, ci.city
FROM customer c1
JOIN address a1 ON a1.address_id = c1.address_id
JOIN city ci ON ci.city_id = a1.city_id
JOIN address a2 ON a2.city_id = ci.city_id
JOIN customer c2 ON c2.address_id = a2.address_id AND c2.customer_id > c1.customer_id;
-- 5
SELECT DISTINCT r2.customer_id
FROM rental r1
JOIN inventory i1 ON i1.inventory_id = r1.inventory_id
JOIN inventory i2 ON i2.film_id = i1.film_id
JOIN rental r2 ON r2.inventory_id = i2.inventory_id
WHERE r1.customer_id = 1 AND r2.customer_id <> 1;
-- 6
SELECT DISTINCT ci.city_id, ci.city
FROM customer c JOIN address a ON a.address_id = c.address_id
JOIN city ci ON ci.city_id = a.city_id
WHERE NOT EXISTS (SELECT 1 FROM store s JOIN address sa ON sa.address_id = s.address_id
                  WHERE sa.city_id = ci.city_id);
-- 7
WITH t AS (SELECT s.store_id, p.staff_id, SUM(p.amount) AS total
           FROM payment p JOIN staff s ON s.staff_id = p.staff_id
           GROUP BY s.store_id, p.staff_id),
     r AS (SELECT store_id, staff_id, total,
                  ROW_NUMBER() OVER (PARTITION BY store_id ORDER BY total DESC) AS rn FROM t)
SELECT store_id, staff_id, total FROM r WHERE rn = 1;
-- 8
SELECT a.actor_id, a.first_name, a.last_name FROM actor a
WHERE EXISTS (SELECT 1 FROM film_actor fa JOIN film_category fc ON fc.film_id = fa.film_id
              JOIN category c ON c.category_id = fc.category_id
              WHERE fa.actor_id = a.actor_id AND c.name = 'Action')
  AND EXISTS (SELECT 1 FROM film_actor fa JOIN film_category fc ON fc.film_id = fa.film_id
              JOIN category c ON c.category_id = fc.category_id
              WHERE fa.actor_id = a.actor_id AND c.name = 'Comedy');
-- 9  start from country and LEFT JOIN so empty countries stay
SELECT co.country, COUNT(DISTINCT c.customer_id) AS customers,
       COALESCE(SUM(p.amount), 0) AS revenue
FROM country co
LEFT JOIN city ci ON ci.country_id = co.country_id
LEFT JOIN address a ON a.city_id = ci.city_id
LEFT JOIN customer c ON c.address_id = a.address_id
LEFT JOIN payment p ON p.customer_id = c.customer_id
GROUP BY co.country_id, co.country ORDER BY revenue DESC;
-- 10
SELECT DISTINCT f.title FROM film f
JOIN film_category fc ON fc.film_id = f.film_id
JOIN category cat ON cat.category_id = fc.category_id
JOIN inventory i ON i.film_id = f.film_id
WHERE cat.name = 'Comedy' AND i.store_id = 2
  AND NOT EXISTS (SELECT 1 FROM rental r WHERE r.inventory_id = i.inventory_id AND r.return_date IS NULL);
```

**Free resources and pass mark:** LeetCode 1378, 1068, 183, 577, 1581, 1251, 1075, 181, 197, 570 and the LeetCode SQL 50 join section; HackerRank 'Placements' and 'Symmetric Pairs'. Pass mark: 10 external join problems solved with at most 2 hints, and every predicted row count right on at least 8 of the 10 questions above.

---

### Day 54: Foreign key audit and orphan checks

**Concept description**

An **orphan** is a child row whose parent does not exist (a rental whose customer is missing). InnoDB foreign keys make orphans nearly impossible in the original database, but you still test for them because constraints can be disabled during bulk loads, migrations can bypass them, and copies of tables (like your qa\_ tables) carry no constraints at all. A good audit has two halves: **orphan checks** (child with no parent, should always be zero) and **childless-parent checks** (parent with no children, which may be normal or suspicious, so each result is labelled). Because the rules are all in `information_schema`, you can even generate the check queries instead of typing them.

**How we will learn it**

1. List every foreign key from `information_schema.KEY_COLUMN_USAGE` (Day 1).
2. Write one orphan check per relationship and combine them with UNION ALL.
3. Check parents with no children and label each result expected or suspicious.
4. Generate the orphan queries with CONCAT.

**Practice questions**

1. (Easy) List all foreign keys in sakila with table, column, referenced table and referenced column.
2. (Medium) Write orphan checks for at least 12 relationships and combine them into one result of relationship and orphan\_count.
3. (Medium) Check three parent-without-children cases and label each as expected or suspicious.
4. (Hard) Generate the orphan queries automatically from information\_schema using CONCAT.
5. (Medium) Explain why you still run orphan tests when foreign keys exist.
6. (Medium) How can you prove an orphan test really works when it returns zero?

**Answers**

```sql
-- 1
SELECT table_name, column_name, referenced_table_name, referenced_column_name
FROM information_schema.KEY_COLUMN_USAGE
WHERE table_schema = 'sakila' AND referenced_table_name IS NOT NULL;
-- 2  repeat the pattern for the remaining relationships
SELECT 'rental.customer_id -> customer' AS relationship, COUNT(*) AS orphan_count
FROM rental c LEFT JOIN customer p ON p.customer_id = c.customer_id WHERE p.customer_id IS NULL
UNION ALL SELECT 'rental.inventory_id -> inventory', COUNT(*)
FROM rental c LEFT JOIN inventory p ON p.inventory_id = c.inventory_id WHERE p.inventory_id IS NULL
UNION ALL SELECT 'payment.customer_id -> customer', COUNT(*)
FROM payment c LEFT JOIN customer p ON p.customer_id = c.customer_id WHERE p.customer_id IS NULL
UNION ALL SELECT 'payment.rental_id -> rental', COUNT(*)
FROM payment c LEFT JOIN rental p ON p.rental_id = c.rental_id
WHERE c.rental_id IS NOT NULL AND p.rental_id IS NULL
UNION ALL SELECT 'inventory.film_id -> film', COUNT(*)
FROM inventory c LEFT JOIN film p ON p.film_id = c.film_id WHERE p.film_id IS NULL
UNION ALL SELECT 'film_actor.actor_id -> actor', COUNT(*)
FROM film_actor c LEFT JOIN actor p ON p.actor_id = c.actor_id WHERE p.actor_id IS NULL
UNION ALL SELECT 'film_actor.film_id -> film', COUNT(*)
FROM film_actor c LEFT JOIN film p ON p.film_id = c.film_id WHERE p.film_id IS NULL
UNION ALL SELECT 'film_category.film_id -> film', COUNT(*)
FROM film_category c LEFT JOIN film p ON p.film_id = c.film_id WHERE p.film_id IS NULL
UNION ALL SELECT 'film_category.category_id -> category', COUNT(*)
FROM film_category c LEFT JOIN category p ON p.category_id = c.category_id WHERE p.category_id IS NULL
UNION ALL SELECT 'customer.address_id -> address', COUNT(*)
FROM customer c LEFT JOIN address p ON p.address_id = c.address_id WHERE p.address_id IS NULL
UNION ALL SELECT 'address.city_id -> city', COUNT(*)
FROM address c LEFT JOIN city p ON p.city_id = c.city_id WHERE p.city_id IS NULL
UNION ALL SELECT 'city.country_id -> country', COUNT(*)
FROM city c LEFT JOIN country p ON p.country_id = c.country_id WHERE p.country_id IS NULL
UNION ALL SELECT 'store.manager_staff_id -> staff', COUNT(*)
FROM store c LEFT JOIN staff p ON p.staff_id = c.manager_staff_id WHERE p.staff_id IS NULL;
-- 3
SELECT 'film with no inventory' AS check_name, COUNT(*) AS rows_found, 'EXPECTED: not every film is stocked' AS verdict
FROM film f LEFT JOIN inventory i ON i.film_id = f.film_id WHERE i.inventory_id IS NULL
UNION ALL SELECT 'customer with no rentals', COUNT(*), 'SUSPICIOUS if above 0'
FROM customer c LEFT JOIN rental r ON r.customer_id = c.customer_id WHERE r.rental_id IS NULL
UNION ALL SELECT 'actor with no films', COUNT(*), 'SUSPICIOUS if above 0'
FROM actor a LEFT JOIN film_actor fa ON fa.actor_id = a.actor_id WHERE fa.film_id IS NULL;
-- 4  copy the generated statements from the result and run them
SELECT CONCAT('SELECT ''', table_name, '.', column_name, ''' AS relationship, COUNT(*) AS orphan_count FROM ',
       table_name, ' c LEFT JOIN ', referenced_table_name, ' p ON p.', referenced_column_name,
       ' = c.', column_name, ' WHERE c.', column_name, ' IS NOT NULL AND p.',
       referenced_column_name, ' IS NULL;') AS generated_sql
FROM information_schema.KEY_COLUMN_USAGE
WHERE table_schema = 'sakila' AND referenced_table_name IS NOT NULL;
-- 5  constraints can be switched off for a load, migrations can bypass them, legacy
--    data may predate them, and copied tables have none. Tests find what rules missed.
-- 6  inject an orphan into a copy and watch the count rise (Day 61)
```

**Free resources and pass mark:** the MySQL Reference Manual page for `INFORMATION_SCHEMA KEY_COLUMN_USAGE` and the Sakila schema diagram. Pass mark: at least 12 relationships covered, every one returning a count, and you can explain every non-zero result.

---

### Day 55: NULL and blank profiling, defect counters

**Concept description**

**Profiling** means counting how many values break a simple rule before you decide what to test. Two kinds of emptiness must be counted separately: **NULL** (no value) and a **blank** (an empty string, or only spaces). Counting NULLs in a row of columns uses the pattern `SUM(col IS NULL)`, or `COUNT(*) - COUNT(col)`. Adding a PASS or FAIL label with CASE turns counts into tests. For wide tables, type nothing by hand: generate the expressions from `information_schema.COLUMNS`.

**How we will learn it**

1. Count NULLs per column for one table in a single row.
2. Count NULLs and blanks separately for columns that allow both.
3. Add a PASS/FAIL status.
4. Generate the counting query for a table, then for every table.

**Practice questions**

1. (Easy) In one row, count NULLs in each column of customer.
2. (Medium) For address, count NULL and empty-string values of address2, postal\_code and phone.
3. (Medium) Turn three of those counts into checks with a PASS or FAIL status column.
4. (Medium) For film, return one row counting violations of length <= 0, rental\_rate <= 0, replacement\_cost <= 0, rental\_duration <= 0 and rating IS NULL.
5. (Hard) How would you check a 50-column table for NULLs quickly? Generate the SUM(col IS NULL) expressions for customer from information\_schema.COLUMNS.
6. (Hard) Generate one query that returns table\_name, column\_name and null\_count for every nullable column in every base table.
7. (Medium) Why must you distinguish NULL from an empty string in every check?

**Answers**

```sql
-- 1
SELECT COUNT(*) - COUNT(customer_id) AS id_nulls, COUNT(*) - COUNT(store_id) AS store_nulls,
       COUNT(*) - COUNT(first_name) AS first_nulls, COUNT(*) - COUNT(last_name) AS last_nulls,
       COUNT(*) - COUNT(email) AS email_nulls, COUNT(*) - COUNT(address_id) AS address_nulls,
       COUNT(*) - COUNT(create_date) AS created_nulls
FROM customer;
-- 2
SELECT SUM(address2 IS NULL) AS a2_null, SUM(address2 = '') AS a2_blank,
       SUM(postal_code IS NULL) AS pc_null, SUM(postal_code = '') AS pc_blank,
       SUM(phone IS NULL) AS ph_null, SUM(phone = '') AS ph_blank
FROM address;
-- 3
WITH c AS (
  SELECT 'customer.email is NULL' AS check_name, SUM(email IS NULL) AS failed FROM customer
  UNION ALL SELECT 'address.phone is blank', SUM(phone = '') FROM address
  UNION ALL SELECT 'address.postal_code is blank', SUM(postal_code = '') FROM address)
SELECT check_name, failed, CASE WHEN failed = 0 THEN 'PASS' ELSE 'FAIL' END AS status FROM c;
-- 4  a NULL length makes the comparison NULL, which SUM ignores; test NULLs separately
SELECT SUM(length <= 0) AS bad_length, SUM(rental_rate <= 0) AS bad_rate,
       SUM(replacement_cost <= 0) AS bad_cost, SUM(rental_duration <= 0) AS bad_duration,
       SUM(rating IS NULL) AS null_rating
FROM film;
-- 5  run the generated statement
SELECT CONCAT('SELECT ',
  GROUP_CONCAT(CONCAT('SUM(`', column_name, '` IS NULL) AS `', column_name, '_nulls`')
               ORDER BY ordinal_position),
  ' FROM customer;') AS generated_sql
FROM information_schema.COLUMNS
WHERE table_schema = 'sakila' AND table_name = 'customer';
-- 6  raise the limit first, then copy the single generated statement and run it
SET SESSION group_concat_max_len = 1000000;
SELECT GROUP_CONCAT(CONCAT('SELECT ''', c.table_name, ''' AS table_name, ''', c.column_name,
       ''' AS column_name, SUM(`', c.column_name, '` IS NULL) AS null_count FROM `', c.table_name, '`')
       SEPARATOR ' UNION ALL ') AS generated_sql
FROM information_schema.COLUMNS c
JOIN information_schema.TABLES t ON t.table_schema = c.table_schema AND t.table_name = c.table_name
WHERE c.table_schema = 'sakila' AND c.is_nullable = 'YES' AND t.table_type = 'BASE TABLE';
-- 7  NULL means no value was recorded; a blank is a value someone entered. A check for
--    one never catches the other, and applications often treat them differently.
```

**Free resources and pass mark:** LeetCode 1517 and 1683; the MySQL manual's Flow Control Functions page and `information_schema.COLUMNS`. Pass mark: you distinguish NULL from empty string in every check.

---

### Day 56: Duplicate detection and keep-or-delete previews

**Concept description**

A **duplicate** is a row that repeats something that should be unique. The first job is to define the **business key**: the columns that should identify a row (an email, a (film\_id, actor\_id) pair, a (rental\_date, inventory\_id, customer\_id) combination). Exact duplicates are found with GROUP BY and HAVING; stricter duplicates normalise first with `LOWER(TRIM(...))`; and `ROW_NUMBER() OVER (PARTITION BY business_key ORDER BY id)` numbers each copy so you can decide which one to **keep** (number 1) and which to remove. Always write the SELECT that previews a DELETE before you write the DELETE.

**How we will learn it**

1. Find exact duplicates, then stricter duplicates after normalising text.
2. Check bridge tables for repeated pairs.
3. Number copies with ROW\_NUMBER and label KEEP or DELETE without deleting.
4. Look for near-duplicates that differ only in one column.

**Practice questions**

1. (Easy) Find duplicate emails in customer, then a stricter version ignoring case and surrounding spaces.
2. (Medium) Find duplicate (film\_id, actor\_id) rows in film\_actor and duplicate (film\_id, category\_id) rows in film\_category.
3. (Medium) Flag every extra copy of a rental with ROW\_NUMBER over (rental\_date, inventory\_id, customer\_id).
4. (Hard) List which row of each duplicate group you would keep and which you would delete, without deleting.
5. (Hard) Find near-duplicate customers: the same name after LOWER(TRIM()) but different emails.
6. (Medium) Write the DELETE that removes duplicate emails from qa\_customer while keeping the lowest customer\_id (run only in your qa\_ copy, after previewing).

**Answers**

```sql
-- 1
SELECT email, COUNT(*) FROM customer GROUP BY email HAVING COUNT(*) > 1;
SELECT LOWER(TRIM(email)) AS e, COUNT(*) FROM customer GROUP BY e HAVING COUNT(*) > 1;
-- 2  expect no rows in clean Sakila
SELECT film_id, actor_id, COUNT(*) FROM film_actor GROUP BY film_id, actor_id HAVING COUNT(*) > 1;
SELECT film_id, category_id, COUNT(*) FROM film_category GROUP BY film_id, category_id HAVING COUNT(*) > 1;
-- 3
SELECT rental_id, customer_id, inventory_id, rental_date,
  ROW_NUMBER() OVER (PARTITION BY rental_date, inventory_id, customer_id ORDER BY rental_id) AS copy_no
FROM rental;   -- wrap in a CTE and filter copy_no > 1 to list extras
-- 4
WITH n AS (
  SELECT rental_id,
    ROW_NUMBER() OVER (PARTITION BY rental_date, inventory_id, customer_id ORDER BY rental_id) AS rn,
    COUNT(*) OVER (PARTITION BY rental_date, inventory_id, customer_id) AS copies
  FROM rental)
SELECT rental_id, CASE WHEN rn = 1 THEN 'KEEP' ELSE 'DELETE' END AS action
FROM n WHERE copies > 1;
-- 5
SELECT LOWER(TRIM(first_name)) AS fn, LOWER(TRIM(last_name)) AS ln,
       COUNT(*) AS accounts, COUNT(DISTINCT email) AS emails
FROM customer GROUP BY fn, ln HAVING COUNT(*) > 1 AND COUNT(DISTINCT email) > 1;
-- 6  preview first: SELECT c1.customer_id with the same join and condition
DELETE c1 FROM qa_customer c1
JOIN qa_customer c2 ON c1.email = c2.email AND c1.customer_id > c2.customer_id;
```

**Free resources and pass mark:** LeetCode 182 (Duplicate Emails) and 196 (Delete Duplicate Emails); DataLemur's free 'Duplicate Job Listings'. Pass mark: you can write a duplicate test for any table in under 5 minutes.

---

### Day 57: Format and case validation

**Concept description**

Format validation checks that values look the way the rules say: emails with one @ and a valid domain, names without stray spaces, phone numbers with digits only, names in the expected capitalisation. Write the **rule in words first**, then express it with REGEXP, TRIM, LENGTH or string functions. The big trap is collation: MySQL's default text comparison ignores case, so `first_name <> UPPER(first_name)` finds nothing even when mixed-case names exist. Use `BINARY` or a binary collation (`COLLATE utf8mb4_bin`) when case matters. Sakila stores customer names in upper case, which makes it a good test of this trap.

**How we will learn it**

1. Write the rule in a sentence, then the query.
2. Test the case trap on literals: compare with and without BINARY.
3. Find whitespace problems with `col <> TRIM(col)`.
4. Show stored versus corrected values side by side.

**Practice questions**

1. (Medium) Define the rules for a valid email (exactly one @, valid characters, a dot in the domain) and find customers that break them.
2. (Easy) Find name columns with leading or trailing whitespace in customer, actor and staff.
3. (Medium) Find phone numbers in address that are blank, too short (under 7 characters) or contain non-digit characters.
4. (Hard) Prove that a plain comparison misses case defects, then find rows where first\_name is not all upper case.
5. (Hard) Show the stored first\_name beside the expected form for every mismatch, after you decide the rule.

**Answers**

```sql
-- 1
SELECT customer_id, email FROM customer
WHERE LENGTH(email) - LENGTH(REPLACE(email, '@', '')) <> 1
   OR email NOT REGEXP '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+[.][A-Za-z]{2,}$';
-- 2
SELECT 'customer' AS tbl, customer_id AS id FROM customer
WHERE first_name <> TRIM(first_name) OR last_name <> TRIM(last_name)
UNION ALL SELECT 'actor', actor_id FROM actor
WHERE first_name <> TRIM(first_name) OR last_name <> TRIM(last_name)
UNION ALL SELECT 'staff', staff_id FROM staff
WHERE first_name <> TRIM(first_name) OR last_name <> TRIM(last_name);
-- 3
SELECT address_id, phone FROM address
WHERE phone = '' OR CHAR_LENGTH(phone) < 7 OR phone REGEXP '[^0-9]';
-- 4  plain gives 1 (equal), strict gives 0 (different)
SELECT 'Mary' = UPPER('Mary') AS plain, BINARY 'Mary' = BINARY UPPER('Mary') AS strict;
SELECT customer_id, first_name FROM customer WHERE BINARY first_name <> BINARY UPPER(first_name);
SELECT customer_id, first_name FROM customer
WHERE first_name COLLATE utf8mb4_bin <> UPPER(first_name);   -- same result, binary collation
-- 5  if the rule is 'all upper case' the expected value is UPPER(); if the rule were
--    proper case you would compare with the CONCAT(UPPER(LEFT()), LOWER(SUBSTRING())) form
SELECT customer_id, first_name AS stored, UPPER(first_name) AS expected
FROM customer WHERE BINARY first_name <> BINARY UPPER(first_name);
```

**Free resources and pass mark:** LeetCode 1517 (Find Users With Valid E-Mails), 1667 (Fix Names in a Table), 1683 (Invalid Tweets); the MySQL manual's String Functions and Regular Expressions pages. Pass mark: you catch the case-sensitivity trap on your own.

---

### Day 58: Range and business-rule validation

**Concept description**

A **business rule** is a statement about the data that should always hold: an amount is positive, a return comes after its rental, a payment is not earlier than the rental it pays for, a film's rental duration is between 3 and 7 days. Each rule becomes a query that returns the violating rows. Where no rule is written down, **derive bounds from the data** with MIN and MAX, then decide whether the extremes are plausible. Every test needs a one-line rationale; a query without a reason is hard to defend when it fails.

**How we will learn it**

1. List the rule in words, then write the violation query.
2. Use MIN and MAX to see the real ranges before choosing bounds.
3. Compare related tables (payment against rental) to check cross-table rules.
4. Decide which violations would be real defects and which have a business explanation.

**Practice questions**

1. (Easy) Find payments with amount <= 0 and rentals where return\_date < rental\_date.
2. (Medium) Find payments whose payment\_date is earlier than the related rental\_date.
3. (Medium) Find films whose rental\_duration is outside 3 to 7, whose replacement\_cost is below rental\_rate, or whose rating is NULL or outside the allowed set.
4. (Medium) Show MIN and MAX of rental\_rate, replacement\_cost and length, and choose defensible bounds.
5. (Hard) Rank rentals kept out more than 30 days (customer, film, days). Also list unreturned rentals older than 30 days relative to the latest rental\_date.
6. (Hard) Classify each payment as equal, higher or lower than its film's rental\_rate. Which group could be explained by a business rule and which would be real defects?
7. (Medium) Write one rationale sentence for each rule above.

**Answers**

```sql
-- 1
SELECT payment_id, amount FROM payment WHERE amount <= 0;
SELECT rental_id FROM rental WHERE return_date < rental_date;
-- 2
SELECT p.payment_id, p.payment_date, r.rental_date
FROM payment p JOIN rental r ON r.rental_id = p.rental_id
WHERE p.payment_date < r.rental_date;
-- 3
SELECT film_id, title, rental_duration, rental_rate, replacement_cost, rating FROM film
WHERE rental_duration NOT BETWEEN 3 AND 7 OR replacement_cost < rental_rate
   OR rating IS NULL OR rating NOT IN ('G','PG','PG-13','R','NC-17');
-- 4
SELECT MIN(rental_rate), MAX(rental_rate), MIN(replacement_cost), MAX(replacement_cost),
       MIN(length), MAX(length) FROM film;
-- 5
SELECT r.rental_id, r.customer_id, f.title,
       DATEDIFF(r.return_date, r.rental_date) AS days_out,
       RANK() OVER (ORDER BY DATEDIFF(r.return_date, r.rental_date) DESC) AS extremeness
FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id
WHERE DATEDIFF(r.return_date, r.rental_date) > 30;
SELECT rental_id, customer_id FROM rental
WHERE return_date IS NULL
  AND DATEDIFF((SELECT MAX(rental_date) FROM rental), rental_date) > 30;
-- 6  HIGHER is explained by late fees. LOWER has no obvious business reason, so
--    review those rows. Zero or negative amounts are defects.
SELECT CASE WHEN p.amount = f.rental_rate THEN 'EQUAL' WHEN p.amount > f.rental_rate THEN 'HIGHER'
            ELSE 'LOWER' END AS relation, COUNT(*) AS payments
FROM payment p JOIN rental r ON r.rental_id = p.rental_id
JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id GROUP BY relation;
-- 7  example: 'A return cannot precede its rental, because time cannot run backwards.'
```

**Free resources and pass mark:** LeetCode 1327, 1141, 1683 and Triangle Judgement (validation-rule problems); DataLemur's free data-validation style questions. Pass mark: you write a short rationale for every rule, not just a query.

---

### Day 59: Percentages and rates done right

**Concept description**

A percentage is a numerator divided by a **denominator**, and most wrong percentages come from choosing the denominator carelessly. Decide in words first: 'of all returned rentals, what share were late?'. Unreturned rentals have an unknown outcome, so they usually stay out of the denominator, or are handled by an explicit second rule. In MySQL `/` returns a decimal, but `DIV` truncates, so `7 DIV 10` is 0. Three ways to count a share give the same number only when NULLs are handled the same way: `SUM(CASE WHEN cond THEN 1 ELSE 0 END) / COUNT(*)`, `COUNT(CASE WHEN cond THEN 1 END) / COUNT(*)` and `AVG(CASE WHEN cond THEN 1 ELSE 0 END)`. Note that a rule's definition matters: here **late** means `DATEDIFF(return_date, rental_date) > rental_duration`, which counts calendar days, while Day 29 compared exact times.

**How we will learn it**

1. Write the late rule and the denominator in one sentence each.
2. Compute the overall rate, then per store, then per customer.
3. Compute the same rate three ways and explain each difference.
4. Handle unreturned rentals explicitly.

**Practice questions**

1. (Easy) What percentage of returned rentals were returned late?
2. (Medium) Show the late-return percentage per store (store of the inventory copy).
3. (Hard) Show customers with at least 10 returned rentals and more than 20 percent late returns.
4. (Hard) Compute the late rate with SUM(CASE), COUNT(CASE) and AVG(CASE). Show a version where unreturned rentals make them disagree and explain how NULL affects each.
5. (Medium) Show `SELECT 7 DIV 10, 7 / 10, ROUND(100 * 7 / 10, 1);` and explain which is the safe form for percentages.
6. (Hard) Redefine late so that an unreturned rental counts as late once it is past its rental\_duration relative to the latest rental\_date in the table. How does the rate change?
7. (Medium) Show the percentage of active customers per store, and the percentage who rented in the last 30 days of data.

**Answers**

```sql
-- 1
SELECT ROUND(100 * SUM(CASE WHEN DATEDIFF(r.return_date, r.rental_date) > f.rental_duration
                            THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_pct
FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id WHERE r.return_date IS NOT NULL;
-- 2
SELECT i.store_id,
  ROUND(100 * SUM(CASE WHEN DATEDIFF(r.return_date, r.rental_date) > f.rental_duration
                       THEN 1 ELSE 0 END) / COUNT(*), 2) AS late_pct
FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id WHERE r.return_date IS NOT NULL GROUP BY i.store_id;
-- 3
SELECT r.customer_id, COUNT(*) AS rentals,
  ROUND(100 * AVG(CASE WHEN DATEDIFF(r.return_date, r.rental_date) > f.rental_duration
                       THEN 1 ELSE 0 END), 1) AS late_pct
FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id
JOIN film f ON f.film_id = i.film_id WHERE r.return_date IS NOT NULL
GROUP BY r.customer_id HAVING rentals >= 10 AND late_pct > 20;
-- 4  without the WHERE filter, unreturned rows give a NULL test: SUM/AVG with ELSE 0 treat
--    them as not late but still count them in the denominator (the rate drops);
--    COUNT(CASE ... THEN 1 END) ignores them in the numerator only; AVG(CASE ... THEN 1 END)
--    with no ELSE returns 1 because it averages only the late rows.
SELECT SUM(CASE WHEN DATEDIFF(r.return_date, r.rental_date) > f.rental_duration THEN 1 ELSE 0 END) / COUNT(*) AS via_sum,
       COUNT(CASE WHEN DATEDIFF(r.return_date, r.rental_date) > f.rental_duration THEN 1 END) / COUNT(*) AS via_count,
       AVG(CASE WHEN DATEDIFF(r.return_date, r.rental_date) > f.rental_duration THEN 1 ELSE 0 END) AS via_avg,
       AVG(CASE WHEN DATEDIFF(r.return_date, r.rental_date) > f.rental_duration THEN 1 END) AS avg_no_else
FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id JOIN film f ON f.film_id = i.film_id;
-- (add WHERE r.return_date IS NOT NULL and the first three become identical)
-- 5  0, 0.7000, 70.0. DIV discards the fraction; keep / and round at the end.
SELECT 7 DIV 10, 7 / 10, ROUND(100 * 7 / 10, 1);
-- 6  unreturned and already past due counts as late, using the latest date as 'now'
SELECT ROUND(100 * AVG(CASE
  WHEN r.return_date IS NOT NULL THEN DATEDIFF(r.return_date, r.rental_date) > f.rental_duration
  ELSE DATEDIFF((SELECT MAX(rental_date) FROM rental), r.rental_date) > f.rental_duration END), 2) AS late_pct
FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id JOIN film f ON f.film_id = i.film_id;
-- 7
SELECT store_id, ROUND(100 * AVG(active), 1) AS pct_active FROM customer GROUP BY store_id;
SELECT ROUND(100 * COUNT(DISTINCT customer_id) / (SELECT COUNT(*) FROM customer), 1) AS pct_rented_last_30_days
FROM rental WHERE rental_date > DATE_SUB((SELECT MAX(rental_date) FROM rental), INTERVAL 30 DAY);
```

**Free resources and pass mark:** LeetCode 1211 (Queries Quality and Percentage), 1633 (Percentage of Users Attended a Contest), 1174 (Immediate Food Delivery II). Pass mark: you can describe why unreturned rentals need explicit handling in the late rule.

---

### Day 60: Reconciliation, the five-step source-to-target method

**Concept description**

**Reconciliation** proves that two sources of the same truth agree, such as a report and the tables behind it, or a source table and its copy. Use five steps in order, because each is faster and cheaper than the next: (1) **row counts**, (2) **sums** of key numeric columns, (3) **minimum and maximum** values, (4) **NULL counts** per column, (5) a **row-level diff** (rows in one but not the other, in both directions). Any non-zero difference must be explained, and some will be legitimate: Sakila has payments with no rental and rentals with no payment, and amounts above the film's rate because of late fees. Day 51 introduced the idea; today is the full method.

**How we will learn it**

1. Count rentals without payments and payments without rentals.
2. Compare what customers paid with what their rentals should cost.
3. Compare Sakila's own view `sales_by_store` with your own query.
4. Compute monthly counts and sums two independent ways.
5. Run all five steps between payment and your qa\_payment copy.

**Practice questions**

1. (Easy) Count rentals with no payment and payments with no rental, then show five sample rows of each.
2. (Hard) Per customer, compare total payments with the total implied by film.rental\_rate for their rentals and list customers where they differ.
3. (Medium) Compare the built-in sales\_by\_store view with your own revenue per store query. Explain any difference.
4. (Hard) Compute monthly row counts and SUM(amount) for payment in two independent ways and return only months where they disagree.
5. (Hard) Write one SQL statement for each of the five steps comparing payment with qa\_payment.
6. (Medium) Explain every non-zero difference you found, including legitimate ones.

**Answers**

```sql
-- 1
SELECT COUNT(*) AS rentals_without_payment FROM rental r
LEFT JOIN payment p ON p.rental_id = r.rental_id WHERE p.payment_id IS NULL;
SELECT COUNT(*) AS payments_without_rental FROM payment WHERE rental_id IS NULL;
SELECT r.rental_id FROM rental r LEFT JOIN payment p ON p.rental_id = r.rental_id
WHERE p.payment_id IS NULL LIMIT 5;
SELECT payment_id, amount FROM payment WHERE rental_id IS NULL LIMIT 5;
-- 2  differences come from late fees, rentals with no payment and payments with no rental
WITH implied AS (
  SELECT r.customer_id, SUM(f.rental_rate) AS should_pay
  FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id GROUP BY r.customer_id),
 actual AS (SELECT customer_id, SUM(amount) AS paid FROM payment GROUP BY customer_id)
SELECT a.customer_id, i.should_pay, a.paid, a.paid - i.should_pay AS difference
FROM actual a JOIN implied i ON i.customer_id = a.customer_id
WHERE a.paid <> i.should_pay ORDER BY difference DESC;
-- 3  the view groups revenue by the store holding the rented copy
SELECT * FROM sales_by_store;
SELECT i.store_id, SUM(p.amount) AS total_sales
FROM payment p JOIN rental r ON r.rental_id = p.rental_id
JOIN inventory i ON i.inventory_id = r.inventory_id GROUP BY i.store_id;
-- 4  way B adds up daily subtotals; the result should be empty
WITH a AS (SELECT DATE_FORMAT(payment_date, '%Y-%m') AS ym, COUNT(*) AS n, SUM(amount) AS s
           FROM payment GROUP BY ym),
     b AS (SELECT DATE_FORMAT(d.day, '%Y-%m') AS ym, SUM(d.n) AS n, SUM(d.s) AS s
           FROM (SELECT DATE(payment_date) AS day, COUNT(*) AS n, SUM(amount) AS s
                 FROM payment GROUP BY DATE(payment_date)) d GROUP BY ym)
SELECT a.ym, a.n, b.n AS n_b, a.s, b.s AS s_b FROM a LEFT JOIN b ON b.ym = a.ym
WHERE b.ym IS NULL OR a.n <> b.n OR a.s <> b.s;
-- 5
SELECT (SELECT COUNT(*) FROM payment) AS src_rows, (SELECT COUNT(*) FROM qa_payment) AS tgt_rows;   -- 1 counts
SELECT (SELECT SUM(amount) FROM payment) AS src_sum, (SELECT SUM(amount) FROM qa_payment) AS tgt_sum;   -- 2 sums
SELECT (SELECT MIN(amount) FROM payment) AS src_min, (SELECT MIN(amount) FROM qa_payment) AS tgt_min,
       (SELECT MAX(amount) FROM payment) AS src_max, (SELECT MAX(amount) FROM qa_payment) AS tgt_max;   -- 3 min and max
SELECT (SELECT COUNT(*) - COUNT(rental_id) FROM payment) AS src_null_rental,
       (SELECT COUNT(*) - COUNT(rental_id) FROM qa_payment) AS tgt_null_rental;   -- 4 NULL counts
SELECT payment_id, customer_id, rental_id, amount FROM payment
EXCEPT SELECT payment_id, customer_id, rental_id, amount FROM qa_payment;   -- 5 in source, not target
SELECT payment_id, customer_id, rental_id, amount FROM qa_payment
EXCEPT SELECT payment_id, customer_id, rental_id, amount FROM payment;   -- 5 in target, not source
-- 6  expected differences come from your own edits on Day 36 (raised amounts, repointed customer)
```

**Free resources and pass mark:** Sakila documentation on its views; the MySQL manual page on EXCEPT and INTERSECT (8.0.31 or later); LeetCode 1965 and 1158. Pass mark: you can explain every non-zero difference, including legitimate ones.

---

### Day 61: A test sandbox and orphan injection

**Concept description**

You never test destructive ideas on real data. A **sandbox** is a separate schema holding copies of the tables, where you can inject defects and watch your tests react. `CREATE TABLE ... AS SELECT` (CTAS) copies rows and column types, but **not** primary keys, indexes, foreign keys or AUTO\_INCREMENT, so a CTAS copy has no constraints to stop bad data, which is exactly what makes it useful (and why safe-update mode complains about it). The discipline: **write down the result you expect before you run a test**, then compare. A test that was never seen to fail cannot be trusted.

**How we will learn it**

1. Create the schema sakila\_qa and copy six tables into it.
2. Inspect the copy with `SHOW CREATE TABLE` to see what was lost.
3. Inject orphans, predict the counts, then run your Day 54 checks against the copy.

**Practice questions**

1. (Easy) Create sakila\_qa and copy customer, rental, payment, inventory, film and film\_actor into it. What does SHOW CREATE TABLE reveal?
2. (Medium) In the copy, delete three customers that have rentals. Predict the orphan counts, then run the orphan check on rental and payment.
3. (Medium) Insert two film\_actor rows pointing to a film\_id that does not exist and detect them.
4. (Medium) Insert a payment with a NULL rental\_id and a payment pointing at a missing rental. Write one test that separates the two cases.
5. (Hard) Predict the count for five injected defects before running the tests, then compare.
6. (Hard) Write one query that reports orphan counts for four relationships in the copy.

**Answers**

```sql
-- 1  the copy has no primary key, no indexes, no foreign keys
CREATE SCHEMA sakila_qa;
CREATE TABLE sakila_qa.customer AS SELECT * FROM sakila.customer;
CREATE TABLE sakila_qa.rental AS SELECT * FROM sakila.rental;
CREATE TABLE sakila_qa.payment AS SELECT * FROM sakila.payment;
CREATE TABLE sakila_qa.inventory AS SELECT * FROM sakila.inventory;
CREATE TABLE sakila_qa.film AS SELECT * FROM sakila.film;
CREATE TABLE sakila_qa.film_actor AS SELECT * FROM sakila.film_actor;
SHOW CREATE TABLE sakila_qa.customer;
USE sakila_qa;
SET SQL_SAFE_UPDATES = 0;   -- the copies have no keys, so safe-update mode would refuse
-- 2  predict first: orphan rentals = those customers' rentals, orphan payments = their payments
SELECT (SELECT COUNT(*) FROM rental WHERE customer_id IN (1, 2, 3)) AS rentals_to_orphan,
       (SELECT COUNT(*) FROM payment WHERE customer_id IN (1, 2, 3)) AS payments_to_orphan;
DELETE FROM customer WHERE customer_id IN (1, 2, 3);
SELECT COUNT(*) FROM rental r LEFT JOIN customer c ON c.customer_id = r.customer_id WHERE c.customer_id IS NULL;
SELECT COUNT(*) FROM payment p LEFT JOIN customer c ON c.customer_id = p.customer_id WHERE c.customer_id IS NULL;
-- 3  expect 2
INSERT INTO film_actor (actor_id, film_id, last_update) VALUES (1, 99999, NOW()), (2, 99999, NOW());
SELECT COUNT(*) FROM film_actor fa LEFT JOIN film f ON f.film_id = fa.film_id WHERE f.film_id IS NULL;
-- 4
INSERT INTO payment (customer_id, staff_id, rental_id, amount, payment_date, last_update)
VALUES (5, 1, NULL, 1.99, NOW(), NOW()), (5, 1, 99999999, 1.99, NOW(), NOW());
SELECT SUM(p.rental_id IS NULL) AS null_link,
       SUM(p.rental_id IS NOT NULL AND r.rental_id IS NULL) AS missing_rental
FROM payment p LEFT JOIN rental r ON r.rental_id = p.rental_id;
-- 5  write your five predicted counts on paper first, for example: 3 customers deleted ->
--    X orphan rentals, Y orphan payments; 2 film_actor rows -> 2; and so on
-- 6
SELECT 'rental.customer_id' AS relationship, COUNT(*) AS orphans FROM rental c LEFT JOIN customer p ON p.customer_id = c.customer_id WHERE p.customer_id IS NULL
UNION ALL SELECT 'rental.inventory_id', COUNT(*) FROM rental c LEFT JOIN inventory p ON p.inventory_id = c.inventory_id WHERE p.inventory_id IS NULL
UNION ALL SELECT 'payment.customer_id', COUNT(*) FROM payment c LEFT JOIN customer p ON p.customer_id = c.customer_id WHERE p.customer_id IS NULL
UNION ALL SELECT 'inventory.film_id', COUNT(*) FROM inventory c LEFT JOIN film p ON p.film_id = c.film_id WHERE p.film_id IS NULL;
```

**Free resources and pass mark:** the MySQL manual's CREATE TABLE ... SELECT and INSERT pages. Pass mark: all injected orphans detected, and your predicted counts were right at least 4 times out of 5.

---

### Day 62: Mutation testing, proving your tests can fail

**Concept description**

**Mutation testing** checks the tests themselves. You deliberately inject known defects (mutations) into the sandbox and see which tests notice. A defect no test catches shows a gap. Keep a **scoreboard**: defect, which test caught it, or MISSED. Include **subtle** defects, such as a case-different duplicate, a return one second before the rental, a payment off by 0.01 and a trailing space, because careless tests miss exactly those. For each miss, write the test that closes the gap, reset the sandbox and run again until all are caught.

**How we will learn it**

1. Rebuild a fresh sakila\_qa (Day 61 statements).
2. Write ten independent tests that return zero rows when clean.
3. Inject ten defects and run every test.
4. Record the scoreboard and fix the misses.

**Practice questions**

1. (Medium) Inject these ten defects into sakila\_qa: a duplicate customer, a NULL email, a negative payment, a return before rental, a whitespace-padded name, an orphan rental, a payment off by 0.01, a mixed-case name, a missing inventory row and a future-dated rental.
2. (Hard) Write a test for each defect and combine them in one query returning test name and failing count.
3. (Medium) Record a scoreboard of defect, caught by which test, or MISSED.
4. (Hard) Which defects are most likely to be missed, and why? Write a test or fix for each miss.
5. (Medium) Reset the sandbox and re-run until you catch all ten.

**Answers**

```sql
-- 1  run in sakila_qa (SET SQL_SAFE_UPDATES = 0 first)
INSERT INTO customer SELECT customer_id + 10000, store_id, first_name, last_name, email, address_id, active, create_date, last_update FROM customer WHERE customer_id = 11;
UPDATE customer SET email = NULL WHERE customer_id = 12;
UPDATE payment SET amount = -1.00 WHERE payment_id = 13;
UPDATE rental SET return_date = rental_date - INTERVAL 1 DAY WHERE rental_id = 14;
UPDATE customer SET first_name = CONCAT(' ', first_name) WHERE customer_id = 15;
UPDATE rental SET customer_id = 99999 WHERE rental_id = 16;
UPDATE payment SET amount = amount + 0.01 WHERE payment_id = 17;
UPDATE customer SET last_name = CONCAT(UPPER(LEFT(last_name, 1)), LOWER(SUBSTRING(last_name, 2))) WHERE customer_id = 18;
DELETE FROM inventory WHERE inventory_id = 19;
UPDATE rental SET rental_date = '2030-01-01 10:00:00' WHERE rental_id = 20;
-- 2  each returns the number of rows that violate the rule
SELECT 'duplicate customers' AS test, COUNT(*) AS failed FROM (
  SELECT 1 FROM customer GROUP BY first_name, last_name, address_id HAVING COUNT(*) > 1) d
UNION ALL SELECT 'NULL email', COUNT(*) FROM customer WHERE email IS NULL
UNION ALL SELECT 'amount not positive', COUNT(*) FROM payment WHERE amount <= 0
UNION ALL SELECT 'return before rental', COUNT(*) FROM rental WHERE return_date < rental_date
UNION ALL SELECT 'padded names', COUNT(*) FROM customer WHERE first_name <> TRIM(first_name) OR last_name <> TRIM(last_name)
UNION ALL SELECT 'orphan rental customer', COUNT(*) FROM rental r LEFT JOIN customer c ON c.customer_id = r.customer_id WHERE c.customer_id IS NULL
UNION ALL SELECT 'payment differs from source', COUNT(*) FROM payment p JOIN sakila.payment o ON o.payment_id = p.payment_id WHERE p.amount <> o.amount
UNION ALL SELECT 'name not upper case', COUNT(*) FROM customer WHERE BINARY first_name <> BINARY UPPER(first_name) OR BINARY last_name <> BINARY UPPER(last_name)
UNION ALL SELECT 'rental without inventory', COUNT(*) FROM rental r LEFT JOIN inventory i ON i.inventory_id = r.inventory_id WHERE i.inventory_id IS NULL
UNION ALL SELECT 'future-dated rental', COUNT(*) FROM rental WHERE rental_date > '2006-12-31';
-- 3  keep it as a table
CREATE TABLE scoreboard (defect VARCHAR(40), caught_by VARCHAR(40), status VARCHAR(10));
INSERT INTO scoreboard VALUES ('negative payment', 'amount not positive', 'CAUGHT'),
                              ('payment off by 0.01', 'payment differs from source', 'CAUGHT');
-- 4  most likely missed: the off-by-0.01 payment (no rule forbids it, only a source
--    comparison finds it); the mixed-case name (a plain comparison ignores case); the
--    whitespace name (compared with = under some collations); the missing inventory row
--    (it also creates an orphan rental, so make sure that test exists).
-- 5  rebuild: DROP SCHEMA sakila_qa; then repeat the Day 61 copies and this day's injections
```

**Free resources and pass mark:** your own scoreboard and the MySQL manual's UPDATE and INSERT pages. Pass mark: at least 8 of 10 caught on the first run.

---

### Day 63: The test catalog and the integrity scorecard

**Concept description**

A pile of queries is not a test suite. A **test catalog** records, for every test, its name, purpose, expected result (normally 'zero rows') and **severity** (how bad a failure is). A **scorecard** runs all the tests and reports them in one result: check name, failed count, status. A useful scorecard lists failures first, adds a total row with how many checks passed and failed, and shows the percentage of rows that failed. Reviewing the suite means hunting for **false positives** (a test fails but the data is fine) and **false negatives** (a test passes although a defect exists). Both need a documented example.

**How we will learn it**

1. Define the catalog columns and record five tests.
2. Build the scorecard query with six checks, then extend it to 15 or more.
3. Run it on clean data and on sakila\_qa.
4. Find one false positive and one false negative.

**Practice questions**

1. (Easy) Create a catalog table and record five tests with name, purpose, expected result and severity.
2. (Hard) Build a scorecard with check name, severity, failed count, rows checked, percent failed and status, with failures first and a final total row. Start with six checks.
3. (Medium) Run it on sakila and then on sakila\_qa. What changes?
4. (Medium) Give one false positive and one false negative example from Sakila.
5. (Medium) Which three tests would you write first for a brand-new database if you had only one day?
6. (Medium) Explain the scorecard to a non-technical manager in about 60 seconds.

**Answers**

```sql
-- 1
CREATE TABLE qa_test_catalog (test_id INT AUTO_INCREMENT PRIMARY KEY, test_name VARCHAR(60),
  purpose VARCHAR(120), expected_result VARCHAR(30), severity VARCHAR(10));
INSERT INTO qa_test_catalog (test_name, purpose, expected_result, severity) VALUES
 ('duplicate customer emails', 'each customer has a unique email', 'zero rows', 'HIGH'),
 ('return before rental', 'time order of a rental', 'zero rows', 'HIGH'),
 ('orphan rentals', 'every rental has a customer', 'zero rows', 'HIGH'),
 ('payment amount positive', 'no zero or negative payments', 'zero rows', 'HIGH'),
 ('blank phone numbers', 'phone should be filled in', 'zero rows', 'LOW');
-- 2  extend the checks CTE with more rows of the same shape
WITH checks AS (
  SELECT 'duplicate customer emails' AS check_name, 'HIGH' AS severity,
         (SELECT COUNT(*) FROM (SELECT email FROM customer GROUP BY email HAVING COUNT(*) > 1) d) AS failed,
         (SELECT COUNT(*) FROM customer) AS rows_checked
  UNION ALL SELECT 'return before rental', 'HIGH', (SELECT COUNT(*) FROM rental WHERE return_date < rental_date), (SELECT COUNT(*) FROM rental)
  UNION ALL SELECT 'orphan rentals', 'HIGH', (SELECT COUNT(*) FROM rental r LEFT JOIN customer c ON c.customer_id = r.customer_id WHERE c.customer_id IS NULL), (SELECT COUNT(*) FROM rental)
  UNION ALL SELECT 'payment amount not positive', 'HIGH', (SELECT COUNT(*) FROM payment WHERE amount <= 0), (SELECT COUNT(*) FROM payment)
  UNION ALL SELECT 'blank phone numbers', 'LOW', (SELECT COUNT(*) FROM address WHERE phone = ''), (SELECT COUNT(*) FROM address)
  UNION ALL SELECT 'customers with NULL email', 'MEDIUM', (SELECT COUNT(*) FROM customer WHERE email IS NULL), (SELECT COUNT(*) FROM customer)),
 scored AS (SELECT check_name, severity, failed, rows_checked,
                   CASE WHEN failed = 0 THEN 'PASS' ELSE 'FAIL' END AS status FROM checks)
SELECT check_name, severity, failed, rows_checked,
       ROUND(100 * failed / NULLIF(rows_checked, 0), 2) AS pct_failed, status
FROM (
  SELECT s.*, CASE WHEN s.status = 'FAIL' THEN 0 ELSE 1 END AS grp FROM scored s
  UNION ALL
  SELECT 'TOTAL', '', SUM(failed), SUM(rows_checked),
         CONCAT(SUM(status = 'PASS'), ' passed / ', SUM(status = 'FAIL'), ' failed'), 2 FROM scored
) x ORDER BY grp, failed DESC, check_name;
-- 3  on sakila all pass; on sakila_qa the injected defects turn checks into FAIL
-- 4  false positive: flagging address2 NULL as a failure (it is optional). False negative:
--    first_name <> UPPER(first_name) with the default collation misses a mixed-case name.
-- 5  (1) row counts against the source system, (2) orphan checks for every foreign key,
--    (3) duplicates on the business key, plus NULLs in every required column.
-- 6  'We run N automated checks. Each passes if it finds no bad rows. This many pass, this
--    many fail, and here are the failures in order of seriousness.'
```

**Free resources and pass mark:** your own Day 14 and Day 51 queries and the MySQL manual for UNION, CASE, IFNULL and NULLIF. Pass mark: at least 15 checks, the scorecard runs without edits, and five counts are independently verified.

---

### Day 64: Verifying stored routines against independent queries

**Concept description**

Applications call database **routines** (functions and procedures) and trust the answers. A tester reads what a routine claims to do, then checks its output against an **independent query** written from the business rule. Sakila ships with `inventory_in_stock` (is a copy available?), `film_in_stock` (which copies of a film are available in a store?), `get_customer_balance` (what does a customer owe on a date?) and `rewards_report`. Read each definition with `SHOW CREATE FUNCTION` or `SHOW CREATE PROCEDURE` first. When your result and the routine's result disagree, the answer is in one of three places: your query is wrong, the routine's rule differs from your assumption, or the routine has a defect; reading its logic tells you which.

**How we will learn it**

1. Read the routine and write its rule in one sentence.
2. Write an independent query from that rule.
3. Compare many inputs at once with a query that returns only the disagreements.
4. Explain every difference.

**Practice questions**

1. (Easy) Read inventory\_in\_stock and describe its rule in one sentence.
2. (Medium) Compare inventory\_in\_stock for 20 copies with your own independent test.
3. (Medium) Check that no unreturned rental points at a copy the function calls in stock (expect zero contradictions).
4. (Medium) Call film\_in\_stock for film 1 in store 1 and verify the count with your own query.
5. (Hard) For five customers, compute the balance independently and compare with get\_customer\_balance on a chosen date. Explain differences by reading the function.
6. (Hard) Inspect the signature of rewards\_report, call it, and compare with your own query for the same threshold. Why might it return nothing for this data?
7. (Hard) Show that after a return, a copy becomes available again, using a transaction you roll back.

**Answers**

```sql
-- 1  in plain words: a copy is in stock when it has no rental that is still out
--    (return_date IS NULL). If your copy of the function says otherwise, trust what you read.
SHOW CREATE FUNCTION inventory_in_stock;
-- 2  the two columns must be equal on every row
SELECT i.inventory_id, inventory_in_stock(i.inventory_id) AS from_function,
       CASE WHEN EXISTS (SELECT 1 FROM rental r WHERE r.inventory_id = i.inventory_id AND r.return_date IS NULL)
            THEN 0 ELSE 1 END AS mine
FROM inventory i ORDER BY i.inventory_id LIMIT 20;
-- 3  contradictions: should return no rows
SELECT DISTINCT r.inventory_id FROM rental r
WHERE r.return_date IS NULL AND inventory_in_stock(r.inventory_id) = 1;
-- 4
CALL film_in_stock(1, 1, @count);
SELECT @count;
SELECT COUNT(*) FROM inventory i
WHERE i.film_id = 1 AND i.store_id = 1
  AND NOT EXISTS (SELECT 1 FROM rental r WHERE r.inventory_id = i.inventory_id AND r.return_date IS NULL);
-- 5  read the function first (SHOW CREATE FUNCTION get_customer_balance). The version below
--    follows a common rule: rental fees + one unit per overdue day - payments to date.
--    Adjust it to match the body you read; any remaining gap is what you must explain.
SELECT c.customer_id, get_customer_balance(c.customer_id, '2006-01-01') AS from_function,
  (SELECT COALESCE(SUM(f.rental_rate), 0)
        + COALESCE(SUM(CASE WHEN DATEDIFF(r.return_date, r.rental_date) > f.rental_duration
                            THEN DATEDIFF(r.return_date, r.rental_date) - f.rental_duration ELSE 0 END), 0)
   FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id JOIN film f ON f.film_id = i.film_id
   WHERE r.customer_id = c.customer_id AND r.rental_date <= '2006-01-01')
  - (SELECT COALESCE(SUM(p.amount), 0) FROM payment p
     WHERE p.customer_id = c.customer_id AND p.payment_date <= '2006-01-01') AS mine
FROM customer c WHERE c.customer_id <= 5;
-- 6  the routine looks at the previous calendar month relative to today's date, and this data
--    is from 2005, so an empty result is expected. That is a finding about testability.
SHOW CREATE PROCEDURE rewards_report;
CALL rewards_report(7, 20.00, @rewardees);
SELECT @rewardees;
-- 7  touches an original table, so it ends with ROLLBACK
SELECT rental_id, inventory_id INTO @rid, @inv FROM rental WHERE return_date IS NULL ORDER BY rental_id LIMIT 1;
SELECT inventory_in_stock(@inv) AS before_return;   -- 0
START TRANSACTION;
UPDATE rental SET return_date = NOW() WHERE rental_id = @rid AND return_date IS NULL;
SELECT inventory_in_stock(@inv) AS after_return;    -- 1 if no other open rental holds the copy
ROLLBACK;
SELECT inventory_in_stock(@inv) AS after_rollback;   -- 0 again
```

**Free resources and pass mark:** the MySQL manual (SHOW CREATE FUNCTION, CALL, Stored Routines) and LeetCode 1045 (Customers Who Bought All Products). Pass mark: every discrepancy explained, and 20 of 20 stock checks agree.

---

### Day 65: Verifying triggers inside rolled-back transactions

**Concept description**

A trigger changes data you did not explicitly write, so it needs its own tests. Sakila uses triggers to fill `customer.create_date`, `payment.payment_date` and `rental.rental_date` when you omit them, and to keep `film_text` in step with `film` when a film is inserted, updated or deleted. The safe test pattern is: **START TRANSACTION, make a change, verify the side effect with SELECT, ROLLBACK, then verify the database returned to its starting counts**. A rollback only undoes what the storage engine can roll back, so first confirm the tables involved are InnoDB (check film\_text with `SHOW CREATE TABLE film_text`). If a table were MyISAM, its changes would survive the rollback and you would have to clean up by hand.

**How we will learn it**

1. List the triggers with `SHOW TRIGGERS FROM sakila` and write what each one should do.
2. Record starting row counts.
3. For each trigger: change, verify the side effect, roll back, compare counts.

**Practice questions**

1. (Easy) List Sakila's triggers and write one sentence for each describing its effect.
2. (Medium) In a transaction, insert a customer without a create\_date and verify one was filled in. Roll back and check the customer count.
3. (Hard) In a transaction, insert a film, confirm a matching film\_text row appears, then update the title and confirm film\_text follows, then delete the film and confirm film\_text row is gone. Roll back.
4. (Medium) Insert a payment without a payment\_date and a rental without a rental\_date in a transaction and verify both dates were filled, then roll back.
5. (Medium) Prove that counts for customer, film, film\_text, payment and rental match your starting counts after the rollbacks.

**Answers**

```sql
-- 1  customer_create_date, payment_date and rental_date fill a date on insert;
--    ins_film, upd_film and del_film keep film_text in step with film
SHOW TRIGGERS FROM sakila;
-- starting counts
SELECT (SELECT COUNT(*) FROM customer) AS customers, (SELECT COUNT(*) FROM film) AS films,
       (SELECT COUNT(*) FROM film_text) AS film_texts, (SELECT COUNT(*) FROM payment) AS payments,
       (SELECT COUNT(*) FROM rental) AS rentals;
SHOW CREATE TABLE film_text;   -- confirm ENGINE=InnoDB before relying on ROLLBACK
-- 2  if your server raises error 1364 for the missing date, note it as a finding
START TRANSACTION;
INSERT INTO customer (store_id, first_name, last_name, address_id) VALUES (1, 'TX', 'TESTER', 1);
SELECT customer_id, create_date FROM customer WHERE last_name = 'TESTER';   -- create_date not NULL
ROLLBACK;
SELECT COUNT(*) FROM customer;   -- back to 599
-- 3
START TRANSACTION;
INSERT INTO film (title, description, language_id, rental_duration, rental_rate, replacement_cost)
VALUES ('QA TRIGGER FILM', 'temporary', 1, 3, 0.99, 9.99);
SET @fid = LAST_INSERT_ID();
SELECT * FROM film_text WHERE film_id = @fid;                      -- one row appears
UPDATE film SET title = 'QA TRIGGER FILM 2' WHERE film_id = @fid;
SELECT title FROM film_text WHERE film_id = @fid;                  -- follows the update
DELETE FROM film WHERE film_id = @fid;
SELECT COUNT(*) FROM film_text WHERE film_id = @fid;               -- 0
ROLLBACK;
-- 4
START TRANSACTION;
INSERT INTO rental (inventory_id, customer_id, staff_id) VALUES (1, 1, 1);
SET @rid = LAST_INSERT_ID();
INSERT INTO payment (customer_id, staff_id, rental_id, amount) VALUES (1, 1, @rid, 0.99);
SELECT r.rental_date, p.payment_date FROM rental r JOIN payment p ON p.rental_id = r.rental_id
WHERE r.rental_id = @rid;   -- both filled
ROLLBACK;
-- 5  rerun the starting-count query: every number must match exactly
SELECT (SELECT COUNT(*) FROM customer) AS customers, (SELECT COUNT(*) FROM film) AS films,
       (SELECT COUNT(*) FROM film_text) AS film_texts, (SELECT COUNT(*) FROM payment) AS payments,
       (SELECT COUNT(*) FROM rental) AS rentals;
```

**Free resources and pass mark:** the MySQL manual pages on Trigger Syntax and START TRANSACTION. Pass mark: counts after rollback exactly match your starting counts, every time.

---

### Day 66: Layered verification with CTEs and window functions

**Concept description**

A big test query is hard to trust. **Layered verification** builds it from named steps (CTEs) and verifies **each layer independently** with a simple query, so a mistake shows up in the layer where it happened. Name each CTE for what it means (rentals\_by\_customer, not t1) so a colleague can follow the logic without reading the code. Window functions slot into the same pattern: compute in a CTE, filter outside. Today also covers four report patterns testers meet constantly: a multi-part customer summary, the second-highest value per group, the top three with ties, and gaps between consecutive events.

**How we will learn it**

1. Build a customer lifetime summary from three CTEs.
2. Check each CTE's totals against a plain query on the base table.
3. Apply DENSE\_RANK and RANK for per-group rankings.
4. Use LAG to find gaps between consecutive rentals.

**Practice questions**

1. (Medium) Build a customer lifetime summary from three CTEs: rentals, payments and late returns.
2. (Medium) Verify each CTE total with an independent query.
3. (Hard) For each category, find the film with the second-highest revenue.
4. (Hard) Show the top 3 earning films per category, handling ties correctly.
5. (Hard) Find customers with a gap of more than 14 days between consecutive rentals.
6. (Medium) Take your longest earlier test and rewrite it as named CTE steps.

**Answers**

```sql
-- 1
WITH rental_counts AS (SELECT customer_id, COUNT(*) AS rentals FROM rental GROUP BY customer_id),
     payment_totals AS (SELECT customer_id, COUNT(*) AS payments, SUM(amount) AS total_paid
                        FROM payment GROUP BY customer_id),
     late_counts AS (
       SELECT r.customer_id,
              SUM(CASE WHEN DATEDIFF(r.return_date, r.rental_date) > f.rental_duration THEN 1 ELSE 0 END) AS late_returns
       FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id
       JOIN film f ON f.film_id = i.film_id GROUP BY r.customer_id)
SELECT c.customer_id, c.first_name, c.last_name, rc.rentals, pt.payments, pt.total_paid, lc.late_returns
FROM customer c
LEFT JOIN rental_counts rc ON rc.customer_id = c.customer_id
LEFT JOIN payment_totals pt ON pt.customer_id = c.customer_id
LEFT JOIN late_counts lc ON lc.customer_id = c.customer_id;
-- 2  each layer's grand total equals the base table: 16044 rentals, all payments, and late
--    returns equal the overall late count from Day 59
SELECT COUNT(*) FROM rental;
SELECT COUNT(*), SUM(amount) FROM payment;
-- 3
WITH film_rev AS (
  SELECT fc.category_id, f.film_id, f.title, SUM(p.amount) AS revenue
  FROM payment p JOIN rental r ON r.rental_id = p.rental_id
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id JOIN film_category fc ON fc.film_id = f.film_id
  GROUP BY fc.category_id, f.film_id, f.title),
 ranked AS (SELECT *, DENSE_RANK() OVER (PARTITION BY category_id ORDER BY revenue DESC) AS dr FROM film_rev)
SELECT category_id, title, revenue FROM ranked WHERE dr = 2;
-- 4
WITH film_rev AS (
  SELECT fc.category_id, f.title, SUM(p.amount) AS revenue
  FROM payment p JOIN rental r ON r.rental_id = p.rental_id
  JOIN inventory i ON i.inventory_id = r.inventory_id
  JOIN film f ON f.film_id = i.film_id JOIN film_category fc ON fc.film_id = f.film_id
  GROUP BY fc.category_id, f.film_id, f.title),
 ranked AS (SELECT *, RANK() OVER (PARTITION BY category_id ORDER BY revenue DESC) AS rnk FROM film_rev)
SELECT category_id, title, revenue, rnk FROM ranked WHERE rnk <= 3;
-- 5
WITH g AS (SELECT customer_id, rental_date,
  DATEDIFF(rental_date, LAG(rental_date) OVER (PARTITION BY customer_id ORDER BY rental_date, rental_id)) AS gap
  FROM rental)
SELECT DISTINCT customer_id FROM g WHERE gap > 14;
-- 6  name every step for its meaning and check each one with a simple query
```

**Free resources and pass mark:** LeetCode 176 (Second Highest Salary), 185 (Department Top Three Salaries), 180 (Consecutive Numbers), 603. Pass mark: a teammate could read each CTE name and understand the step without reading the code.

---

### Day 67: Date and boundary testing

**Concept description**

Boundaries are where bugs live: the last second of a month, the first minute of the next, a date equal to the limit. On a DATETIME column, `BETWEEN '2005-08-01' AND '2005-08-31'` stops at midnight on the 31st and misses the rest of that day; the half-open form `>= '2005-08-01' AND < '2005-09-01'` does not. Other date tests compare dates across related rows (a customer created after their first rental, a payment in a different month from its rental) and look for unusual patterns (a month with far fewer rows than its neighbours). Some findings will be properties of the sample data, not bugs; part of the skill is saying so.

**How we will learn it**

1. Run the BETWEEN form and the half-open form on the same month and compare.
2. Probe the edges: the last and first minutes around a month boundary.
3. Compare dates across related tables.
4. Look for odd months and quiet days.

**Practice questions**

1. (Medium) Count August 2005 rentals with BETWEEN and with the half-open range. List the rows one form misses.
2. (Hard) Show rentals in the last 10 minutes of each month and the first 10 minutes of the next.
3. (Medium) Find customers whose create\_date is later than their first rental. What do you conclude?
4. (Medium) Find payments whose month differs from their rental's month.
5. (Hard) Show monthly rental counts and flag any month far below the average of its neighbours.
6. (Medium) Show active customers per day over the last 30 days of data.
7. (Medium) Show unreturned rentals older than 30 days (relative to the latest rental date), grouped by store.

**Answers**

```sql
-- 1
SELECT COUNT(*) FROM rental WHERE rental_date BETWEEN '2005-08-01' AND '2005-08-31';
SELECT COUNT(*) FROM rental WHERE rental_date >= '2005-08-01' AND rental_date < '2005-09-01';
SELECT rental_id, rental_date FROM rental
WHERE rental_date >= '2005-08-01' AND rental_date < '2005-09-01'
  AND NOT (rental_date BETWEEN '2005-08-01' AND '2005-08-31');   -- the missed rows
-- 2
SELECT rental_id, rental_date FROM rental
WHERE rental_date >= TIMESTAMP(LAST_DAY(rental_date)) + INTERVAL 1 DAY - INTERVAL 10 MINUTE
   OR rental_date < TIMESTAMP(DATE_FORMAT(rental_date, '%Y-%m-01')) + INTERVAL 10 MINUTE;
-- 3  in standard Sakila every customer is flagged: create_date is a load date in 2006 while
--    rentals are from 2005. That is a property of the sample data, to be recorded as an
--    observation, not fixed.
SELECT c.customer_id, c.create_date, MIN(r.rental_date) AS first_rental
FROM customer c JOIN rental r ON r.customer_id = c.customer_id
GROUP BY c.customer_id, c.create_date HAVING c.create_date > MIN(r.rental_date);
-- 4
SELECT p.payment_id, p.payment_date, r.rental_date
FROM payment p JOIN rental r ON r.rental_id = p.rental_id
WHERE DATE_FORMAT(p.payment_date, '%Y-%m') <> DATE_FORMAT(r.rental_date, '%Y-%m');
-- 5  May 2005 and February 2006 are partial months in this data, so expect them flagged
WITH m AS (SELECT DATE_FORMAT(rental_date, '%Y-%m') AS ym, COUNT(*) AS n FROM rental GROUP BY ym),
     x AS (SELECT ym, n, LAG(n) OVER (ORDER BY ym) AS prev_n, LEAD(n) OVER (ORDER BY ym) AS next_n FROM m)
SELECT ym, n, prev_n, next_n FROM x
WHERE n < 0.5 * (COALESCE(prev_n, next_n) + COALESCE(next_n, prev_n)) / 2;
-- 6
SELECT DATE(rental_date) AS day, COUNT(DISTINCT customer_id) AS active_customers
FROM rental WHERE rental_date > DATE_SUB((SELECT MAX(rental_date) FROM rental), INTERVAL 30 DAY)
GROUP BY day ORDER BY day;
-- 7
SELECT i.store_id, COUNT(*) AS long_unreturned
FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id
WHERE r.return_date IS NULL
  AND DATEDIFF((SELECT MAX(rental_date) FROM rental), r.rental_date) > 30
GROUP BY i.store_id;
```

**Free resources and pass mark:** LeetCode 197 (Rising Temperature), 1141 (User Activity for the Past 30 Days I), 550; the MySQL manual's Date and Time Functions page. Pass mark: you never use BETWEEN on a DATETIME end date without a reason.

---

### Day 68: Capstone B, design and build a 30-test suite

**Concept description**

Today you design a complete integrity suite from a plan, as a tester would before touching the keyboard. A plan covers five categories: **structural** (keys, types, indexes, row counts), **content** (duplicates, NULLs, formats), **business rules**, **reconciliation** and **behavior** (routines and triggers). Every test returns zero rows on pass, has a plain-English description a non-SQL colleague can understand, and a severity. You then run the whole suite through the scorecard from Day 63 and prove key numbers **two independent ways**.

**How we will learn it**

1. Write the 30-test catalog (the table below is a starting point; reorder or replace tests to suit you).
2. Implement each test using the queries from the day shown, plus the three structural queries below.
3. Feed all tests into the Day 63 scorecard.
4. Add five two-path proofs.

| Category | Tests |
| --- | --- |
| Structural (6) | S1 every base table has a primary key; S2 all foreign keys have zero orphans (Day 54); S3 required columns are NOT NULL as designed; S4 key table row counts equal baseline; S5 money and date columns have expected types; S6 every foreign key column is indexed |
| Content (8) | C1 duplicate customer emails; C2 duplicate film\_actor pairs; C3 duplicate film\_category pairs; C4 NULL or blank required customer fields; C5 email format; C6 whitespace in names; C7 name case rule; C8 phone digits only |
| Business rules (8) | B1 payment amount above zero; B2 return not before rental; B3 payment not before rental; B4 rental\_duration 3 to 7; B5 replacement\_cost not below rental\_rate; B6 rating in allowed set; B7 no copy rented twice at once; B8 no future-dated rentals |
| Reconciliation (5) | R1 rentals versus payments, gaps explained; R2 sales\_by\_store versus own query; R3 monthly sums two ways; R4 pivot totals equal group totals; R5 customer paid versus implied |
| Behavior (3) | V1 inventory\_in\_stock agrees with own query; V2 film\_in\_stock agrees; V3 triggers fill dates (rolled-back) |

**Practice questions**

1. (Medium) Create the catalog table (Day 63) and record all 30 tests with a plain-English description and severity.
2. (Medium) Implement the three structural tests not covered earlier: S1, S4 and S6.
3. (Hard) Add all tests to one scorecard query that returns check name, failed count and status.
4. (Hard) Run it on untouched sakila. All 30 must pass. Investigate anything that does not.
5. (Hard) Add five two-path proofs: key numbers computed two independent ways, shown side by side.

**Answers**

```sql
-- 1  reuse qa_test_catalog; add a description column
ALTER TABLE qa_test_catalog ADD COLUMN plain_english VARCHAR(200);
INSERT INTO qa_test_catalog (test_name, purpose, expected_result, severity, plain_english)
VALUES ('S1 primary keys', 'every table can identify its rows', 'zero rows', 'HIGH',
        'Lists any table that has no primary key.');
-- repeat for the other 29 tests
-- 2  S1: base tables without a primary key
SELECT t.table_name FROM information_schema.TABLES t
LEFT JOIN information_schema.TABLE_CONSTRAINTS tc
  ON tc.table_schema = t.table_schema AND tc.table_name = t.table_name AND tc.constraint_type = 'PRIMARY KEY'
WHERE t.table_schema = 'sakila' AND t.table_type = 'BASE TABLE' AND tc.constraint_name IS NULL;
-- S4: baseline row counts, returning only the tables that differ
SELECT * FROM (
  SELECT 'actor' AS tbl, COUNT(*) AS actual, 200 AS expected FROM actor
  UNION ALL SELECT 'film', COUNT(*), 1000 FROM film
  UNION ALL SELECT 'customer', COUNT(*), 599 FROM customer
  UNION ALL SELECT 'rental', COUNT(*), 16044 FROM rental
  UNION ALL SELECT 'inventory', COUNT(*), 4581 FROM inventory) x
WHERE actual <> expected;
-- S6: foreign key columns that are not the first column of any index
SELECT k.table_name, k.column_name FROM information_schema.KEY_COLUMN_USAGE k
WHERE k.table_schema = 'sakila' AND k.referenced_table_name IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM information_schema.STATISTICS s
                  WHERE s.table_schema = k.table_schema AND s.table_name = k.table_name
                    AND s.column_name = k.column_name AND s.seq_in_index = 1);
-- 3  use the Day 63 pattern: one row per test in the checks CTE, each failed count taken
--    from the matching query, wrapped in the scored CTE and the final ORDER BY
-- 4  likely items to explain on clean data: payments with no rental (R1), the create_date
--    observation from Day 67, and any rule you set tighter than the data
-- 5  two-path proofs: each row's two numbers must match
SELECT (SELECT SUM(amount) FROM payment) AS total_direct,
       (SELECT SUM(t) FROM (SELECT SUM(amount) AS t FROM payment GROUP BY customer_id) c) AS total_by_customer;
SELECT (SELECT COUNT(*) FROM rental) AS rentals_direct,
       (SELECT SUM(n) FROM (SELECT COUNT(*) AS n FROM rental GROUP BY customer_id) c) AS rentals_by_customer;
SELECT (SELECT COUNT(*) FROM film) AS films_direct,
       (SELECT SUM(n) FROM (SELECT COUNT(*) AS n FROM film GROUP BY rating) r) AS films_by_rating;
SELECT (SELECT COUNT(*) FROM customer WHERE active = 1) AS active_direct,
       (SELECT SUM(n) FROM (SELECT COUNT(*) AS n FROM customer WHERE active = 1 GROUP BY store_id) s) AS active_by_store;
SELECT (SELECT SUM(amount) FROM payment WHERE rental_id IS NOT NULL) AS revenue_direct,
       (SELECT SUM(revenue) FROM (SELECT SUM(p.amount) AS revenue FROM payment p
         JOIN rental r ON r.rental_id = p.rental_id
         JOIN inventory i ON i.inventory_id = r.inventory_id GROUP BY i.film_id) f) AS revenue_by_film;
```

**Free resources and pass mark:** your own suites from Days 51 and 63 and the MySQL manual for syntax. Pass mark: 30 tests running clean on untouched sakila data.

---

### Day 69: Capstone C, defect injection and the findings report

**Concept description**

A suite is proven only when it catches defects you did not tailor it to. Today you inject twelve defects into a fresh sandbox, including four **subtle** ones that sloppy tests miss, run the suite, record detection, close the gaps and write a one-page report. The report is the deliverable a team reads: what the suite checks, what it does not, what it found, what it missed, and what to test next.

**How we will learn it**

1. Rebuild sakila\_qa from scratch with the Day 61 copies.
2. Run the injection script.
3. Run the suite and record a detection table.
4. Fix every miss, reset and re-run on a new injection.
5. Write the report and rehearse a two-minute walkthrough.

**Practice questions**

1. (Medium) Inject twelve defects (script below), at least four of them subtle.
2. (Medium) Run your Day 68 suite against the sandbox and record a detection table.
3. (Hard) Close every gap and re-run until all twelve are caught. Aim for ten of twelve on the first run.
4. (Medium) Write a one-page findings report.
5. (Medium) Rehearse a two-minute walkthrough of your three best tests.

**Answers**

```sql
-- 1  in sakila_qa (SET SQL_SAFE_UPDATES = 0 first); items 1, 2, 3, 4 and 6 are the subtle ones
INSERT INTO customer SELECT customer_id + 20000, store_id, first_name, LOWER(last_name), LOWER(email),
       address_id, active, create_date, last_update FROM customer WHERE customer_id = 31;   -- 1 case-variant duplicate
UPDATE rental SET return_date = rental_date - INTERVAL 1 SECOND WHERE rental_id = 32;       -- 2 return one second early
UPDATE payment SET amount = amount - 0.01 WHERE payment_id = 33;                            -- 3 payment off by 0.01
UPDATE customer SET email = CONCAT(email, ' ') WHERE customer_id = 34;                      -- 4 trailing space
UPDATE customer SET address_id = 99999 WHERE customer_id = 35;                              -- 5 orphan address
UPDATE inventory SET store_id = 3 - store_id WHERE inventory_id = 36;                       -- 6 wrong store
UPDATE payment SET rental_id = 99999999 WHERE payment_id = 37;                              -- 7 payment for missing rental
INSERT INTO film_actor SELECT * FROM film_actor WHERE actor_id = 1 AND film_id = 1;        -- 8 duplicate pair
UPDATE film SET length = 0 WHERE film_id = 38;                                              -- 9 zero length
UPDATE film SET rental_duration = 30 WHERE film_id = 39;                                    -- 10 impossible duration
UPDATE film SET replacement_cost = 0.50 WHERE film_id = 40;                                 -- 11 cost below rate
UPDATE rental SET rental_date = '2030-06-01 08:00:00' WHERE rental_id = 41;                 -- 12 future rental
-- 2  detection table: one row per defect
CREATE TABLE detection (defect_no INT, defect VARCHAR(40), caught_by VARCHAR(40), status VARCHAR(10));
INSERT INTO detection VALUES (1, 'case-variant duplicate', 'C1 strict duplicate email', 'CAUGHT'),
                             (6, 'wrong store on inventory', NULL, 'MISSED');
-- 3  typical gaps and fixes: a plain = comparison hides defect 4 (use LENGTH(email) <> LENGTH(TRIM(email)));
--    defect 3 and 6 need a comparison to the source:
SELECT p.payment_id FROM payment p JOIN sakila.payment o ON o.payment_id = p.payment_id WHERE p.amount <> o.amount;
SELECT i.inventory_id FROM inventory i JOIN sakila.inventory o ON o.inventory_id = i.inventory_id
WHERE o.store_id <> i.store_id;
-- 4  report outline (one page)
--    Scope: tables and categories covered.   Tests: 30, by category.
--    Defects injected: 12.  Caught first run: X.  Missed: list.  Fixes: new tests added.
--    Not covered: what the suite cannot see (performance, data you never inspected).
--    Next tests to add: three specific ideas.
-- 5  talk through: the rule, the query, a defect it catches, a defect it could miss
```

**Free resources and pass mark:** your own scoreboard and report template. Pass mark: at least 10 of 12 caught on the first run.

---

### Day 70: Interview simulation

**Concept description**

QA and SDET interviews test whether you can produce correct SQL and explain your reasoning under time pressure. Today is a timed simulation: six questions, ten minutes each, one hour total, from a blank editor. Say your assumptions aloud, state the grain (what one row of the result means), predict the row count, then verify with a second method. Score yourself honestly: correct, correct after a hint, or wrong. Also be ready to explain, in two minutes each, how you would check an API response against the database (Day 49 in this guide) and what you test for SQL injection (Day 50).

**How we will learn it**

1. Set a ten-minute timer per question.
2. Narrate as you work, even alone.
3. After each question, verify with a second method before you look at the answers.

**Practice questions**

1. (Easy, 10 min) Find customers who never rented a film, in three forms.
2. (Medium, 10 min) Revenue per category that does not double count after an extra join.
3. (Medium, 10 min) Rentals by month and store as a pivot using conditional aggregation.
4. (Medium, 10 min) Find and rank duplicate customers (by lowercase trimmed email) and keep the earliest.
5. (Hard, 10 min) Reconcile payment and qa\_payment: counts, sums and differing rows.
6. (Hard, 10 min, spoken) How would you test a stored function in a database you have never seen? Also describe how you would test that creating a rental also creates the right payment and inventory state.

**Answers**

```sql
-- 1  expect no rows from each form on clean data
SELECT c.customer_id FROM customer c LEFT JOIN rental r ON r.customer_id = c.customer_id WHERE r.rental_id IS NULL;
SELECT c.customer_id FROM customer c WHERE NOT EXISTS (SELECT 1 FROM rental r WHERE r.customer_id = c.customer_id);
SELECT customer_id FROM customer WHERE customer_id NOT IN (SELECT customer_id FROM rental);
-- 2  aggregate to film level first, then attach the category (one category row per film here)
WITH film_rev AS (
  SELECT i.film_id, SUM(p.amount) AS revenue
  FROM payment p JOIN rental r ON r.rental_id = p.rental_id
  JOIN inventory i ON i.inventory_id = r.inventory_id GROUP BY i.film_id)
SELECT cat.name, SUM(fr.revenue) AS revenue
FROM film_rev fr JOIN film_category fc ON fc.film_id = fr.film_id
JOIN category cat ON cat.category_id = fc.category_id GROUP BY cat.name;
-- 3
SELECT DATE_FORMAT(r.rental_date, '%Y-%m') AS ym,
       SUM(i.store_id = 1) AS store_1, SUM(i.store_id = 2) AS store_2, COUNT(*) AS total
FROM rental r JOIN inventory i ON i.inventory_id = r.inventory_id GROUP BY ym ORDER BY ym;
-- 4  keep the earliest create_date (ties by lowest customer_id)
WITH n AS (
  SELECT customer_id, email, create_date,
    ROW_NUMBER() OVER (PARTITION BY LOWER(TRIM(email)) ORDER BY create_date, customer_id) AS rn,
    COUNT(*) OVER (PARTITION BY LOWER(TRIM(email))) AS copies
  FROM customer)
SELECT customer_id, email, CASE WHEN rn = 1 THEN 'KEEP' ELSE 'DELETE' END AS action FROM n WHERE copies > 1;
-- 5  counts, sums, then rows in each direction (see Day 60 for the full five steps)
SELECT (SELECT COUNT(*) FROM payment) AS n_src, (SELECT COUNT(*) FROM qa_payment) AS n_tgt,
       (SELECT SUM(amount) FROM payment) AS s_src, (SELECT SUM(amount) FROM qa_payment) AS s_tgt;
SELECT payment_id, customer_id, rental_id, amount FROM payment
EXCEPT SELECT payment_id, customer_id, rental_id, amount FROM qa_payment;
SELECT payment_id, customer_id, rental_id, amount FROM qa_payment
EXCEPT SELECT payment_id, customer_id, rental_id, amount FROM payment;
-- 6  spoken answer outline:
--    Read the definition. List inputs, outputs and the rule in plain words.
--    Choose normal, boundary (NULL, zero, maximum, empty) and invalid inputs.
--    Write an independent query for the same rule and compare over many inputs, showing only disagreements.
--    Check side effects (rows written, triggers fired) inside a transaction you roll back.
--    Rental flow: after the insert, check one rental row with a date, one linked payment equal to the
--    film's rate, the copy no longer in stock, and counts unchanged after ROLLBACK.
```

**Free resources and pass mark:** HackerRank SQL or LeetCode with a timer, DataLemur free questions, and the LeetCode SQL 50 plan. Pass mark: at least 4 of 6 correct within the time limit.

---

### Day 71: Retrospective and next steps

**Concept description**

The fastest way to improve is to study your own mistakes. An **error log** records each mistake with a theme (for example 'NULL in NOT IN', 'wrong denominator', 'fan-out', 'collation'), what went wrong and what fixed it. Today you group the log into themes, redo what you missed cold, confirm your suite still works on a fresh copy, practise a short spoken answer and plan the next 30 days. Because a log is just a table, you can analyse it with the skills you now have.

**How we will learn it**

1. Collect every mistake you wrote down since Day 1 into one table.
2. Query it for the top five themes and for whether new mistakes are falling over time.
3. Redo the Day 70 questions you missed, cold.
4. Solve three new medium problems in 45 minutes: one join, one conditional aggregation, one window function.
5. Re-run the Day 68 suite on a fresh sakila copy.
6. Write your next goals.

**Practice questions**

1. (Easy) Create the error log table and record five entries.
2. (Medium) Find your top five recurring themes.
3. (Medium) Compare the number of new mistakes in the first half of the course with the second half.
4. (Medium) Redo the Day 70 questions you missed, from a blank screen.
5. (Hard) Re-run the Day 68 suite on a fresh sakila copy and confirm it still passes.
6. (Medium) Prepare a 90-second answer to 'What does SQL testing mean to you, and what is your strongest example?'
7. (Medium) Write three specific skills for the next 30 days, one resource each (for example query performance on large tables, a second schema, a larger dataset, or running SQL checks from your test automation framework).

**Answers**

```sql
-- 1
CREATE TABLE qa_error_log (
  id INT AUTO_INCREMENT PRIMARY KEY, logged_on DATE, day_no INT,
  theme VARCHAR(40), what_went_wrong VARCHAR(200), fix VARCHAR(200));
INSERT INTO qa_error_log (logged_on, day_no, theme, what_went_wrong, fix) VALUES
 ('2026-11-02', 7, 'NULL handling', 'used = NULL', 'use IS NULL'),
 ('2026-11-09', 15, 'wrong denominator', 'counted unreturned rentals', 'filter returned rows'),
 ('2026-11-20', 16, 'fan-out', 'joined payments to actors', 'aggregate before joining'),
 ('2026-12-01', 57, 'collation', 'plain compare missed case', 'use BINARY'),
 ('2026-12-05', 59, 'wrong denominator', 'forgot ELSE 0 in AVG(CASE)', 'add ELSE 0');
-- 2
SELECT theme, COUNT(*) AS times FROM qa_error_log GROUP BY theme ORDER BY times DESC, theme LIMIT 5;
-- 3  fewer entries later is the goal
SELECT CASE WHEN day_no <= 35 THEN 'first half' ELSE 'second half' END AS phase, COUNT(*) AS mistakes
FROM qa_error_log GROUP BY phase;
-- 4, 5  redo the missed Day 70 questions; run the Day 68 scorecard on a fresh copy
-- 6  structure: one sentence of definition, one example, one result.
--    'SQL testing is proving, with queries, that data and database behavior match the rules.
--    My strongest example: I injected twelve defects into a copy, my suite caught ten, and I
--    wrote two new tests to close the gaps.'
-- 7  example: skill 'query performance' with resource 'MySQL EXPLAIN documentation'
```

**Free resources and pass mark:** the LeetCode SQL 50 plan (problems you have not yet attempted) and your error log. Pass mark: your error log shows fewer new mistakes this week than in your first weeks.

---

## Appendix A: Practice method, interview explanations and free resources

This appendix collects the working method and resources so you can use them with any day of the course.

**Working method for every problem**

1. **Predict** the row count or result shape before you run the query.
2. **Verify** with a second method (a COUNT, a direct SUM, or a different query form).
3. **Log** each mistake in your error log (Day 71).
4. Difficulty tags used in the problem bank: **W** warm-up, **C** core, **I** interview-style, **S** stretch. If a day's list is too long for one hour on a weekday, do W, C and I and leave S for the weekend.

**Interview-style explanations and where this guide teaches them**

| Question | Where |
| --- | --- |
| Explain WHERE versus HAVING with an example where swapping them changes the result | Below |
| Why do you still run orphan tests when foreign keys exist? | Day 54 |
| Reproduce a fan-out and fix it by aggregating before joining | Day 53 |
| How do you decide a percentage's denominator without integer-division mistakes? | Day 59 |
| How would you check a 50-column table for NULLs quickly? | Day 55 |
| Describe a five-step source-to-target reconciliation | Day 60 |
| Explain the scorecard to a non-technical manager in 60 seconds | Day 63 |
| What does SQL testing mean to you? (90 seconds) | Day 71 |

```sql
-- WHERE filters rows before grouping: only long films are counted per rating
SELECT rating, COUNT(*) AS long_films FROM film WHERE length > 120 GROUP BY rating;
-- HAVING filters groups after grouping: every film is counted, but only for ratings
-- that contain at least one long film. Swapping the clauses changes the numbers.
SELECT rating, COUNT(*) AS all_films FROM film GROUP BY rating HAVING MAX(length) > 120;
```

**Free resources by topic**

| Topic and days | Practice sources |
| --- | --- |
| Joins and anti-joins (Days 14 to 19, 53) | LeetCode 1378, 1068, 183, 577, 1581, 1251, 1075, 181, 197, 570, 1045; LeetCode SQL 50 join set; HackerRank 'Placements' and 'Symmetric Pairs'; the Sakila schema diagram in the MySQL docs |
| Aggregation, CASE and pivots (Days 9 to 13, 59) | LeetCode 596, 182, 1141, 1907, 1193, 1211, 1633, 1174, 550, Confirmation Rate, Capital Gain/Loss, Reformat Department Table; HackerRank 'Occupations'; Mode SQL Tutorial (aggregate functions); DataLemur free problems |
| Validation, strings and regular expressions (Days 27, 28, 55 to 58) | LeetCode 1517, 1683, 1667, 1327, Triangle Judgement, Patients With a Condition; MySQL manual: String Functions, Regular Expressions, Flow Control Functions, NULL values |
| Subqueries, CTEs and windows (Days 21 to 26, 31 to 34, 66) | LeetCode 176, 185, 180, 603, 197; MySQL manual: Window Functions, WITH (Common Table Expressions), Date and Time Functions |
| Changing data, triggers and routines (Days 35 to 44, 64, 65) | MySQL manual: START TRANSACTION, CREATE TRIGGER, CREATE TABLE ... SELECT, Stored Routines |
| Reconciliation and audits (Days 54, 60) | MySQL manual: INFORMATION\_SCHEMA KEY\_COLUMN\_USAGE, EXCEPT and INTERSECT (8.0.31 or later); LeetCode 1965 and 1158; Sakila documentation on its views |
| APIs, JSON and security (Days 48 to 50) | MySQL manual: JSON Functions, JSON\_TABLE, Prepared Statements (PREPARE and EXECUTE); OWASP SQL Injection Prevention Cheat Sheet; OWASP Web Security Testing Guide, 'Testing for SQL Injection'; PortSwigger Web Security Academy SQL injection labs (free, intentionally vulnerable practice sites only) |
| Test data management (Day 44) | MySQL manual: INSERT ... ON DUPLICATE KEY UPDATE, CREATE TABLE ... LIKE, SHA2 and string functions |
| Interview practice (Days 70, 71) | HackerRank SQL, DataLemur free questions and the LeetCode SQL 50 plan, always with a timer |

---

## What you can do now, and where to go next

You started with what a table is and finished by verifying a live workflow. You can now filter, sort, summarize, join, nest queries, rank and compare rows with window functions, change data with transactions, build views, procedures and triggers, read query plans, design tables, audit data quality, validate API responses against the database and test for SQL injection.

To keep the skills sharp, re-do one checkpoint (Days 8, 20, 26, 34) each week without looking at the answers, rewrite old queries using a different technique (a join as EXISTS, a subquery as a CTE), and apply the same habits to a real database at work: measure row counts at every join, run a SELECT before every change, and keep a small set of zero-row health checks.
