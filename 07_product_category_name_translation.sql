-- Fresh database setup only; do not rerun on an existing populated schema.
-- Replace E:/olist_ecommerce_dataset/ with your CSV directory if needed.

USE olist_ecommerce;

CREATE TABLE product_category_name_translation(
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100) NOT NULL
);

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE
"E:/olist_ecommerce_dataset/product_category_name_translation.csv"
INTO TABLE product_category_name_translation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SHOW WARNINGS;

SELECT COUNT(*) AS total_categories
FROM product_category_name_translation;

-- Expected: 71.
