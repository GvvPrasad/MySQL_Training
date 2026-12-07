**Database:** It is an application where data is stored in Tables format. 
A table is a grid: each row is one record and each column is one attribute with a name and a type. 


**SQL (Structured Query Language):** is used to perform operations on the records stored in the database, such as updating records, inserting records, deleting records, creating and modifying database tables, views, etc. SQL is not a database system, but it is a query language


**Types of Databases:**
1. Relational Database (There is a relation between 2 or more tables by using at least 1 common column)
    - EX: MySQL, SQL Server, PostreSQL
2. Non-Relational Database (there is no relation between 2 tables)
    - EX: MangoDB, Hbase


**DESCRIBE** command display the structure of a database table, view, schema and metadata.
- Column Name: The label or identifier for the data field.
- Data Type: The format of the data (e.g., VARCHAR, INT, DATE, FLOAT).
- Nullability: Whether the column is allowed to be empty (YES or NO, or NULL vs. NOT NULL).
- Key Constraints: Whether the column is a Primary Key (PRI), Foreign Key, or has an index (UNI).
- Default Values: Any preset value assigned if none is provided during an insert (DEFAULT).
- Extra Information: Additional attributes like auto_increment


**Keys**
 - A primary key is a column (or set of columns) whose value uniquely identifies each row and is never empty.
- A foreign key is a column whose values must match the primary key of another table; this is how tables are linked.


**CREATE TABLE** statement to define a new table's name, columns, data types, and rules (constraints) in SQL
```SQL
CREATE TABLE table_name (
    column1 datatype constraint,
    column2 datatype constraint,
    column3 datatype constraint
);

```

**SHOW CREATE TABLE <Table_Name>** gives the exact statement is used to create a existing tabel
CONSTRAINT example 
```SQL
CONSTRAINT `fk_payment_customer` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`customer_id`) ON DELETE RESTRICT ON UPDATE CASCADE,\n  
``` 
- CONSTRAINT fk_payment_customer: Assigns a name to this constraint.
- FOREIGN KEY (customer_id): Specifies that customer_id in the payment table is a foreign key.
- REFERENCES customer(customer_id): Connects it to the customer_id column in the customer table.
- ON DELETE RESTRICT: Prevents deleting a customer if that customer has payment records.
- ON UPDATE CASCADE: If the customer's ID changes, the corresponding customer_id values in the payment table are automatically updated.

**Information_schema** is a special system database in MySQL. It stores metadata
KEY_COLUMN_USAGE is a system table that provides information about columns involved in keys, such as:
- Primary keys (PK)
- Foreign keys (FK)
- Unique constraints