-- Fresh database setup only; do not rerun on an existing populated schema.
-- Replace E:/olist_ecommerce_dataset/ with your CSV directory if needed.

USE olist_ecommerce;

CREATE TABLE order_items (
    order_id CHAR(32) NOT NULL,
    order_item_id INT NOT NULL,
    product_id CHAR(32) NOT NULL,
    seller_id CHAR(32) NOT NULL,
    shipping_limit_date DATETIME NOT NULL,
    price DECIMAL(12,2) NOT NULL,
    freight_value DECIMAL(12,2) NOT NULL,

    PRIMARY KEY (order_id, order_item_id),

    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (seller_id) REFERENCES sellers(seller_id)
);

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE
"E:/olist_ecommerce_dataset/olist_order_items_dataset.csv"
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;


SHOW WARNINGS;

SELECT COUNT(*) AS total_order_items
FROM order_items;

-- Expected: 112650.
