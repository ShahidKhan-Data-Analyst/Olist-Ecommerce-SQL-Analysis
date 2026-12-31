-- Olist E-Commerce Business Analysis: 18 questions.
-- Read-only queries; run after all eight source tables have been imported.
-- Sales = item price; freight is separate unless the KPI explicitly includes it.
-- Delivery delay uses calendar days (DATEDIFF). All monetary values are in BRL.

USE olist_ecommerce;

-- Q01. Find the top 5 customer states with the highest number of successfully delivered orders.
select c.customer_state,count(o.order_id) as total_delivered_orders from orders o
join customers c on o.customer_id = c.customer_id
where o.order_status = 'delivered'
group by c.customer_state
order by total_delivered_orders desc
limit 5;

-- Q02. Find the average delivery time in days for each customer state and sort the results from fastest to slowest.
select c.customer_state,round(avg(datediff(o.order_delivered_customer_date,o.order_purchase_timestamp)),2) as average_delivery_time from orders o
join customers c on o.customer_id = c.customer_id
where o.order_status='delivered'
group by c.customer_state
order by average_delivery_time asc;

-- Q03. Find the total number of late-delivered orders for each customer state and sort the results from highest to lowest.
select c.customer_state,count(o.order_id) as late_delivery_orders from orders o
join customers c on o.customer_id = c.customer_id
where o.order_status = 'delivered' and  datediff(o.order_delivered_customer_date, o.order_estimated_delivery_date)>0
group by c.customer_state
order by late_delivery_orders desc;

-- Q04. Calculate the late delivery percentage for each customer state and sort the results from highest to lowest.
select count(o.order_id) as total_delivered_orders,c.customer_state,round(
sum(case
when datediff(o.order_delivered_customer_date,o.order_estimated_delivery_date)>0
then 1
else 0
end)/count(o.order_id)*100,2) as late_delivery_percentage
from orders o
join customers c on o.customer_id=c.customer_id
where o.order_status='delivered'
and o.order_delivered_customer_date is not null
and o.order_estimated_delivery_date is not null
group by c.customer_state
order by late_delivery_percentage desc;

-- Q05. Find the average delay in days for late-delivered orders in each customer state. Sort the results from highest to lowest.
select c.customer_state,count(o.order_id)as late_delivery_orders,round(
avg(datediff(o.order_delivered_customer_date,o.order_estimated_delivery_date)
),2) as average_delay_days
from orders o
join customers c on o.customer_id=c.customer_id
where o.order_status='delivered' AND DATEDIFF(o.order_delivered_customer_date, o.order_estimated_delivery_date) > 0
group by c.customer_state
order by average_delay_days desc;

-- Q06. Find the top 10 customers who have the highest number of successfully delivered orders.
select c.customer_unique_id,count(o.order_id) as delivered_orders from orders o
join customers c on o.customer_id=c.customer_id
where o.order_status='delivered'
group by c.customer_unique_id
order by count(o.order_id) desc
limit 10;

-- Q07. Calculate the total number of customers, repeat customers and repeat customer percentage based on delivered orders.
with customer_orders as(
select c.customer_unique_id,count(o.order_id) as delivered_orders from orders o
join customers c on o.customer_id=c.customer_id
where o.order_status='delivered'
group by c.customer_unique_id
)
select count(*) as total_customers,sum(
case when delivered_orders >1 then 1
else 0
end) as repeat_customers,
round(sum(case when delivered_orders>1 then 1 else 0 end)/count(*) *100,2) as repeat_customer_percentage
from customer_orders;

-- Q08. Calculate the total orders, canceled orders and cancellation percentage for each customer state. Sort the results from highest to lowest cancellation percentage.
select
    c.customer_state,
    COUNT(o.order_id) AS total_orders,
    SUM(CASE WHEN o.order_status = 'canceled' THEN 1 ELSE 0 END) AS canceled_orders,
    ROUND(
        (SUM(CASE WHEN o.order_status = 'canceled' THEN 1 ELSE 0 END) / COUNT(o.order_id)) * 100,
        2
    ) AS cancellation_percentage
FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY cancellation_percentage DESC;

-- Q09. Calculate the total product sales, total freight charges, gross order value and average order value for successfully delivered orders.
select round(sum(oi.price),2) as total_product_sales,round(sum(oi.freight_value),2) as total_freight_charges,
round(sum(oi.price+oi.freight_value),2) as gross_order_value,
ROUND(SUM(oi.price + oi.freight_value) / COUNT(DISTINCT o.order_id), 2) AS average_order_value
from orders o
join order_items oi on o.order_id=oi.order_id
where o.order_status='delivered';

-- Q10. Calculate the monthly total product sales and total delivered orders. Sort the results chronologically.
select round(sum(oi.price),2) as total_product_sales,date_format(o.order_purchase_timestamp,'%Y-%m') as order_month,
COUNT(DISTINCT o.order_id) as total_delivered_orders from orders o
join order_items oi on o.order_id=oi.order_id
where o.order_status='delivered'
group by order_month
order by order_month asc;

-- Q11. Calculate the month-over-month (MoM) sales growth percentage from January 2017 to August 2018.
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        ROUND(SUM(oi.price), 2) AS total_sales
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
      AND o.order_purchase_timestamp >= '2017-01-01'
      AND o.order_purchase_timestamp < '2018-09-01'
    GROUP BY order_month
),

sales_comparison AS (
    SELECT
        order_month,
        total_sales,
        LAG(total_sales) OVER (ORDER BY order_month)
            AS previous_month_sales
    FROM monthly_sales
)

SELECT
    order_month,
    total_sales,
    previous_month_sales,
    ROUND(
        (total_sales - previous_month_sales) /
        NULLIF(previous_month_sales, 0) * 100, 2
    ) AS growth_percentage
FROM sales_comparison
ORDER BY order_month;

-- Q12. Find the top 10 English product categories with the highest total product sales for successfully delivered orders.
-- Also calculate the number of items sold in each category.
SELECT
    COALESCE(t.product_category_name_english,
             p.product_category_name, 'Unknown') AS category_english,
    COUNT(oi.order_item_id) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_product_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
LEFT JOIN product_category_name_translation t
    ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY category_english
ORDER BY total_product_sales DESC
LIMIT 10;

-- Q13. Find the top 10 sellers based on total product sales for successfully delivered orders.
-- Include their state, total items sold and total unique delivered orders.

SELECT
    s.seller_id,
    s.seller_state,
    COUNT(DISTINCT o.order_id) AS total_unique_orders,
    COUNT(oi.order_item_id) AS total_items_sold,
    ROUND(SUM(oi.price), 2) AS total_product_sales
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN sellers s ON oi.seller_id = s.seller_id
WHERE o.order_status = 'delivered'
GROUP BY s.seller_id, s.seller_state
ORDER BY total_product_sales DESC
LIMIT 10;

-- Q14. Calculate the total delivered orders, total product sales and average order value (excluding freight) for each customer state.
-- Sort the results by total product sales in descending order.
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_delivered_orders,
    ROUND(SUM(oi.price), 2) AS total_product_sales,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2)
        AS average_order_value_excluding_freight
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY total_product_sales DESC;

-- Q15. Analyze each payment method by calculating the total payment records, unique delivered orders and total payment amount.
-- Sort by total payment amount in descending order.
SELECT
    op.payment_type,
    COUNT(*) AS total_payment_records,
    COUNT(DISTINCT o.order_id) AS unique_delivered_orders,
    ROUND(SUM(op.payment_value), 2) AS total_payment_amount
FROM orders o
JOIN order_payments op ON o.order_id = op.order_id
WHERE o.order_status = 'delivered'
GROUP BY op.payment_type
ORDER BY total_payment_amount DESC;

-- Q16. Compare the gross order value with the actual payment amount for successfully delivered orders,
-- and identify how many orders have a payment difference greater than BRL 0.01.
WITH item_totals AS (
    SELECT
        order_id,
        SUM(price + freight_value) AS gross_order_value
    FROM order_items
    GROUP BY order_id
),
payment_totals AS (
    SELECT
        order_id,
        SUM(payment_value) AS actual_payment_amount
    FROM order_payments
    GROUP BY order_id
),
order_comparison AS (
    SELECT
        o.order_id,
        it.gross_order_value,
        pt.actual_payment_amount,
        ABS(it.gross_order_value - pt.actual_payment_amount)
            AS abs_difference
    FROM orders o
    JOIN item_totals it ON o.order_id = it.order_id
    JOIN payment_totals pt ON o.order_id = pt.order_id
    WHERE o.order_status = 'delivered'
)
SELECT
    COUNT(*) AS total_compared_orders,
    ROUND(SUM(gross_order_value), 2) AS total_gross_order_value,
    ROUND(SUM(actual_payment_amount), 2) AS total_actual_payment_amount,
    ROUND(SUM(actual_payment_amount) - SUM(gross_order_value), 2)
        AS net_difference,
    COUNT(CASE WHEN abs_difference > 0.01 THEN 1 END)
        AS mismatched_orders
FROM order_comparison;

-- Q17. Compare the average review score and total reviewed orders between late-delivered and on-time-delivered orders.
WITH order_review_scores AS (
    SELECT
        order_id,
        COUNT(*) AS review_count,
        AVG(review_score) AS order_avg_review_score
    FROM order_reviews
    GROUP BY order_id
)
SELECT
    CASE
        WHEN DATEDIFF(o.order_delivered_customer_date,
                      o.order_estimated_delivery_date) > 0
        THEN 'Late Delivery'
        ELSE 'On-Time Delivery'
    END AS delivery_status,
    COUNT(*) AS total_reviewed_orders,
    SUM(r.review_count) AS total_reviews,
    ROUND(AVG(r.order_avg_review_score), 2) AS average_review_score
FROM orders o
JOIN order_review_scores r ON o.order_id = r.order_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
GROUP BY delivery_status
ORDER BY average_review_score DESC;

-- Q18. Find the top 3 product categories by total product sales within each customer state for successfully delivered orders.
WITH state_category_sales AS (
    SELECT
        c.customer_state,
        COALESCE(t.product_category_name_english,
                 p.product_category_name,
                 'Unknown') AS category_english,
        ROUND(SUM(oi.price), 2) AS total_product_sales,
        COUNT(oi.order_item_id) AS total_items_sold
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN products p ON oi.product_id = p.product_id
    LEFT JOIN product_category_name_translation t
        ON p.product_category_name = t.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_state, category_english
),
ranked_categories AS (
    SELECT
        customer_state,
        category_english,
        total_items_sold,
        total_product_sales,
        ROW_NUMBER() OVER (
            PARTITION BY customer_state
            ORDER BY total_product_sales DESC, category_english ASC
        ) AS category_rank
    FROM state_category_sales
)
SELECT
    customer_state,
    category_rank,
    category_english,
    total_items_sold,
    total_product_sales
FROM ranked_categories
WHERE category_rank <= 3
ORDER BY customer_state ASC, category_rank ASC;
