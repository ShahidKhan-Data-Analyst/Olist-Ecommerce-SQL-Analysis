-- Fresh database setup only; do not rerun on an existing populated schema.
-- Replace E:/olist_ecommerce_dataset/ with your CSV directory if needed.

USE olist_ecommerce;

CREATE TABLE order_reviews (
    review_id CHAR(32) NOT NULL,
    order_id CHAR(32) NOT NULL,
    review_score INT NOT NULL,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME NOT NULL,
    review_answer_timestamp DATETIME NOT NULL,

    PRIMARY KEY (review_id, order_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

SET GLOBAL local_infile = 1;

LOAD DATA LOCAL INFILE
"E:/olist_ecommerce_dataset/olist_order_reviews_dataset.csv"
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(
    review_id,
    order_id,
    review_score,
    @title,
    @message,
    review_creation_date,
    review_answer_timestamp
)
SET
    review_comment_title = NULLIF(@title, ''),
    review_comment_message = NULLIF(@message, '');

SHOW WARNINGS;
SELECT COUNT(*) AS total_reviews FROM order_reviews;
-- Expected: 99224.
SELECT review_score, COUNT(*) AS review_count
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;

-- Turn local file loading off after imports on this local server.
SET GLOBAL local_infile = 0;
