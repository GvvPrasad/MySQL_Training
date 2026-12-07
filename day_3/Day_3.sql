# Data types

/*
Every column has a data type that controls what it can store. 
The ones most uses: INT (whole numbers), 
VARCHAR(n) (text up to n characters), 
DECIMAL(p,s) (exact numbers with p digits in total, s after the decimal point; use it for money), 
FLOAT/DOUBLE (approximate numbers), 
DATE (a calendar date), 
DATETIME and TIMESTAMP (date plus time), 
ENUM (one value from a fixed list) and 
SET (zero or more values from a fixed list). 
DATETIME stores the value exactly as given; 
TIMESTAMP is stored in UTC and shown in the session's time zone. 
*/

use sakila;

# What is the type of payment.amount, rental.rental_date and film.rating?
describe payment amount;
describe rental rental_date;
describe film rating;

# Which film columns are ENUM and which are SET?
select column_name, data_type from information_schema.columns
where table_schema = 'sakila' and table_name = 'film' AND data_type IN ('set', 'enum');

# List every column in sakila whose type is DECIMAL or ENUM.
SELECT table_name, column_name, data_type FROM information_schema.COLUMNS
WHERE table_schema = 'sakila' AND data_type IN ('decimal', 'enum');

# payment.amount is DECIMAL(5,2). What is the largest value it can hold?
999.99 (5 digits in total, 2 after the point)

# Why is DECIMAL used for money instead of FLOAT?
DECIMAL is exact. FLOAT stores binary approximations, so sums can drift by tiny amounts

# Name one Sakila column of type DATETIME and one of type TIMESTAMP.
SELECT table_name, column_name, data_type FROM information_schema.COLUMNS
WHERE table_schema = 'sakila' AND data_type IN ('datetime', 'timestamp');
