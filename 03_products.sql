-- Fresh database setup only; do not rerun on an existing populated schema.
-- Replace E:/olist_ecommerce_dataset/ with your CSV directory if needed.

USE olist_ecommerce;

CREATE TABLE products (
    product_id CHAR(32) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_lenght INT,
    product_description_lenght INT,
    product_photos_qty INT,
    product_weight_g DECIMAL(10,2),
    product_length_cm DECIMAL(10,2),
    product_height_cm DECIMAL(10,2),
    product_width_cm DECIMAL(10,2)
);

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE
'E:/olist_ecommerce_dataset/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    product_id,
    @category,
    @name_length,
    @description_length,
    @photos,
    @weight,
    @length,
    @height,
    @width
)
SET
    product_category_name = NULLIF(@category, ''),
    product_name_lenght = NULLIF(@name_length, ''),
    product_description_lenght = NULLIF(@description_length, ''),
    product_photos_qty = NULLIF(@photos, ''),
    product_weight_g = NULLIF(@weight, ''),
    product_length_cm = NULLIF(@length, ''),
    product_height_cm = NULLIF(@height, ''),
    product_width_cm = NULLIF(@width, '');

SHOW WARNINGS;

SELECT COUNT(*) AS total_products
FROM products;

-- Expected: 32951.
