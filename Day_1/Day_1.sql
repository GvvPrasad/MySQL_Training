# Databases, tables, rows, columns and keys

# Which MySQL version are you running?
select version();

# List every table and view in sakila.
use sakila;
Show tables;

# In DESCRIBE film, which column is the primary key, and which columns allow NULL (empty values)?
Describe film;

# From SHOW CREATE TABLE payment, name each foreign key, the table it points to, and its ON DELETE and ON UPDATE rules.
/*
CONSTRAINT `fk_payment_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`customer_id`) ON DELETE RESTRICT ON UPDATE CASCADE,\n  
CONSTRAINT `fk_payment_rental` FOREIGN KEY (`rental_id`) REFERENCES `rental` (`rental_id`) ON DELETE SET NULL ON UPDATE CASCADE,\n  
CONSTRAINT `fk_payment_staff` FOREIGN KEY (`staff_id`) REFERENCES `staff` (`staff_id`) ON DELETE RESTRICT ON UPDATE CASCADE\n) 

CONSTRAINT fk_payment_customer: Assigns a name to this constraint.
FOREIGN KEY (customer_id): Specifies that customer_id in the payment table is a foreign key.
REFERENCES customer(customer_id): Connects it to the customer_id column in the customer table.
ON DELETE RESTRICT: Prevents deleting a customer if that customer has payment records.
ON UPDATE CASCADE: If the customer's ID changes, the corresponding customer_id values in the payment table are automatically updated.
*/
show create table payment;

# Using information_schema.KEY_COLUMN_USAGE, list every foreign key in sakila as table, column, referenced table.
/*
referenced_table_name IS NOT NULL: Return only those records where a referenced table exists. In other words, retrieve only foreign key relationships
*/
SELECT table_name, column_name, referenced_table_name
FROM information_schema.KEY_COLUMN_USAGE
WHERE table_schema = 'sakila' AND referenced_table_name IS NOT NULL;

# Record these row counts as your baseline: actor, film, customer, rental, payment, inventory. (Use SELECT COUNT(*) FROM tablename;. You will study COUNT on Day 9; for now just copy the pattern.)
select count(*) from actor;
select count(*) from film;
select count(*) from customer;
select count(*) from rental;
select count(*) from payment;
select count(*) from inventory;