# SELECT and FROM, aliases and DISTINCT

/*
A SELECT statement asks the database to return data. The SELECT clause lists the columns you want and the FROM clause names the table. 
SELECT * means all columns. 
An alias (AS name) gives a column a temporary friendlier name in the output. 
An expression is a calculation, such as rental_rate * 2. 
DISTINCT removes duplicate rows from the result. 
*/

use sakila;


# Show all columns for the first 10 rows of actor.
select * from actor limit 10;


# Show title, rental_rate and length for the first 10 films.
select title, rental_rate, length from film limit 10;


# Show every staff member's first_name, last_name and store_id.
select first_name, last_name, store_id from staff;


# Show each film's title and a column called new_cost equal to replacement_cost plus 10 percent.
select title, (replacement_cost + (replacement_cost * 0.10)) as new_cost from film;
-- select title, replacement_cost (1 + (1 * 0.10)) as new_cost from film;
-- select title, replacement_cost * 1.10 as new_cost from film;


# List the distinct ratings used in film.
select distinct (rating) from film;


# List the distinct (rating, rental_duration) combinations in film.
select distinct rating, rental_duration from film;
