-- Fresh database setup only; do not rerun on an existing populated schema.
-- Replace E:/olist_ecommerce_dataset/ with your CSV directory if needed.

CREATE DATABASE olist_ecommerce
    CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE olist_ecommerce;

CREATE TABLE customers (
    customer_id CHAR(32) PRIMARY KEY,
    customer_unique_id CHAR(32) NOT NULL,
    customer_zip_code_prefix CHAR(5) NOT NULL,
    customer_city VARCHAR(32) NOT NULL,
    customer_state CHAR(2) NOT NULL
);

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE
'E:/olist_ecommerce_dataset/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SHOW WARNINGS;
SELECT COUNT(*) AS total_customer_records FROM customers;
-- Expected: 99441.
DESCRIBE customers;

#Q. Find the total number of unique customers in the customers table.

select count(distinct customer_unique_id) as total_customer_unique_id  from customers;

#Q. Find the total number of unique states in the customers table.

select count(distinct customer_state) as Unique_States from customers;

#Q. Find the total number of unique customer IDs in the customers table.

select count(distinct customer_id) as unique_customer_ids from customers;

#Q. Find the total number of customers whose city name is NULL.

select count(*) as total_customers
from customers
where customer_city is null;

#Q.Find the minimum and maximum length of customer ZIP codes.

select max(char_length(customer_zip_code_prefix)) as max_zip_length,
min(char_length(customer_zip_code_prefix)) as min_zip_length
from customers;

#Q. Find the total number of customer ZIP codes that start with zero.

select count(*) as Zero_starting_zip
from customers
where customer_zip_code_prefix like '0%';

#Q. Find the maximum character length of customer city names in the customers table.
select max(char_length(customer_city)) as max_length_city from customers;
