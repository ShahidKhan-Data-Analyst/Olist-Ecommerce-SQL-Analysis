-- Fresh database setup only; do not rerun on an existing populated schema.
-- Replace E:/olist_ecommerce_dataset/ with your CSV directory if needed.

USE olist_ecommerce;

create table orders(
order_id char(32) primary key not null,
customer_id char(32) not null,
order_status varchar(20) not null,
order_purchase_timestamp datetime not null,
order_approved_at datetime ,
order_delivered_carrier_date datetime,
order_delivered_customer_date datetime,
order_estimated_delivery_date datetime not null,
foreign key(customer_id)
references customers(customer_id)
);

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE
"E:/olist_ecommerce_dataset/olist_orders_dataset.csv"
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    order_id,
    customer_id,
    order_status,
    order_purchase_timestamp,
    @approved_at,
    @carrier_date,
    @customer_date,
    order_estimated_delivery_date
)
SET
    order_approved_at = NULLIF(@approved_at, ''),
    order_delivered_carrier_date = NULLIF(@carrier_date, ''),
    order_delivered_customer_date = NULLIF(@customer_date, '');

SHOW WARNINGS;
SELECT COUNT(*) AS total_orders FROM orders;
-- Expected: 99441.
DESCRIBE orders;

#Find the total number of unique order IDs in the orders table.
select count(distinct order_id) as total_unique_orders from orders;

# Find the total number of orders where the order approval date is NULL.
select count(*) as missing_approval_dates from orders
where order_approved_at is null;

# Find the total number of orders where the carrier delivery date is missing.
select count(*) as missing_carrier_delivery_dates from orders
where order_delivered_carrier_date is null;

# Find the total number of orders where the customer delivery date is missing.
select count(*) as missing_customer_delivery_date from orders
where order_delivered_customer_date is null;

# Find all the unique order statuses available in the orders table.
select distinct order_status as unique_order_status from orders;

# Find the total number of orders for each order status and sort the results from highest to lowest order count.
select count(order_id) as total_order,order_status from orders
group by order_status
order by total_order desc;

#Find the earliest and latest order purchase timestamps in the orders table using a single SQL query.
select  min(order_purchase_timestamp) as earliest_order_purchase,max(order_purchase_timestamp) as latest_order_purchase from orders ;

#Find the total number of orders where the customer delivery date is earlier than the order purchase date.
select count(*) as invalid_delivery_orders from orders
where order_delivered_customer_date < order_purchase_timestamp;

#Find the total number of orders whose customer ID does not exist in the customers table.
select count(*) as Customer_not_exist from orders o
left join customers c on o.customer_id=c.customer_id
where c.customer_id is null;
