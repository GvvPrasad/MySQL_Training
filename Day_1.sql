# Databases, tables, rows, columns and keys

/*
A database is an organized collection of data. In a relational database, data lives in tables. 
A table is a grid: each row is one record (one customer, one film) and each column is one attribute with a name and a type (first_name, rental_rate). 
SQL (Structured Query Language) is the language you use to ask a database questions and to change its data. 
A primary key is a column (or set of columns) whose value uniquely identifies each row and is never empty. 
A foreign key is a column whose values must match the primary key of another table; this is how tables are linked. 
*/


# Which MySQL version are you running?
select version();


# List every table and view in sakila.
use sakila;
Show tables;


# In DESCRIBE film, which column is the primary key, and which columns allow NULL (empty values)?
/*
displays the structure of a database table, view, or schema.
• Column Name: The label or identifier for the data field.
• Data Type: The format of the data (e.g., VARCHAR, INT, DATE, FLOAT).
• Nullability: Whether the column is allowed to be empty (YES or NO, or NULL vs. NOT NULL).
• Key Constraints: Whether the column is a Primary Key (PRI), Foreign Key, or has an index (UNI).
• Default Values: Any preset value assigned if none is provided during an insert (DEFAULT).
• Extra Information: Additional attributes like auto_increment
*/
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
Information_schema is a special system database in MySQL. It stores metadata
KEY_COLUMN_USAGE is a system table that provides information about columns involved in keys, such as:
- Primary keys (PK)
- Foreign keys (FK)
- Unique constraints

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