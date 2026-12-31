# Olist E-Commerce Sales & Operations Analysis — MySQL

**Author:** Shahid Khan  
**Tools:** MySQL 8.0, MySQL Workbench  
**Scope:** 8 relational tables • 550,759 source records • 99,441 orders • 18 business analysis queries

## Project overview

This SQL project analyzes historical Brazilian Olist e-commerce data to understand sales, customer behavior, delivery efficiency, product and seller performance, payment methods, and customer satisfaction. It demonstrates database design, CSV imports, data validation, business analysis, and evidence-based recommendations.

## Key performance indicators

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Successfully delivered orders | 96,478 (97.02%) |
| Product sales from delivered orders | R$ 13,221,498.11 |
| Freight charges on delivered orders | R$ 2,198,275.64 |
| Gross order value including freight | R$ 15,419,773.75 |
| Average gross order value | R$ 159.83 |
| Late deliveries with valid dates | 6,534 / 96,470 (6.77%) |
| Repeat customers among customers with delivered orders | 2,801 / 93,358 (3.00%) |

All monetary amounts are in Brazilian reais (BRL). Product sales mean the sum of item prices, not company profit or net recognized revenue. Gross order value includes freight.

## Business findings

- **Delivery experience:** on-time reviewed orders averaged **4.29/5**, compared with **2.27/5** for late reviewed orders. This is a descriptive association, not proof of causation.
- **Geographic priorities:** São Paulo (SP) generated **R$ 5.07M** in delivered product sales and had the fastest average delivery time (**8.70 days**). Rio de Janeiro (RJ) had **1,495 late orders** and a **12.11%** late rate. Alagoas (AL) had the highest rate (**21.41%**), but only 85 late orders.
- **Sales trend:** November 2017 was the highest-sales month in the observed delivered-order series at **R$ 987,765.37**, up **52.37%** from October.
- **Product categories:** health_beauty led delivered product sales at **R$ 1,233,131.72**, followed by watches_gifts and bed_bath_table.
- **Payments:** credit cards accounted for **78.46%** of payment value on delivered orders. Order-level reconciliation flagged **299** of **96,477** comparable orders with an absolute difference greater than R$ 0.01.
- **Repeat purchasing:** only **3.00%** of customers with delivered orders had more than one delivered order in the observed period. This is an observed repeat-purchase metric, not a lifetime retention rate.

![Monthly sales and review-score comparison](docs/Key_Insights.png)

See the [detailed business findings and recommendations](docs/Business_Findings.md) for the underlying counts, metric definitions, limitations and proposed actions.

## Dataset

[**Brazilian E-Commerce Public Dataset by Olist**](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle). This is anonymized historical commercial data; the purchase dates in the supplied orders file span **September 4, 2016 – October 17, 2018**.

| Table | Grain | Rows |
|---|---|---:|
| customers | Customer ID associated with an order | 99,441 |
| orders | One order | 99,441 |
| products | One product | 32,951 |
| sellers | One seller | 3,095 |
| order_items | One item position within an order | 112,650 |
| order_payments | One payment sequence within an order | 103,886 |
| product_category_name_translation | One Portuguese category translation | 71 |
| order_reviews | One review/order pair | 99,224 |
| **Total** | | **550,759** |

The original dataset also contains geolocation data, which is outside the scope of these analyses. The raw CSVs are not redistributed in this repository. Obtain them from the original dataset page, which lists the dataset license as CC BY-NC-SA 4.0.

## Entity relationship diagram

The database contains six enforced foreign-key relationships and one optional product-category lookup. Composite primary keys are used for item positions, payment sequences and review/order pairs to preserve appropriate granularity.

![Entity relationship diagram of the eight-table MySQL schema](docs/ER_Diagram.png)

The [editable Mermaid source](docs/ER_Diagram.mmd) is included. Category translation is a logical lookup rather than an enforced foreign key, so a missing translation does not exclude a product from sales analysis.

## SQL skills demonstrated

- **Database design:** DDL, primary keys, composite keys, foreign keys, appropriate character, datetime and decimal data types
- **Data loading:** LOAD DATA LOCAL INFILE, CSV handling, NULLIF(), UTF-8 text, import warnings
- **Data validation:** row counts, unique keys, missing values, date consistency and referential integrity
- **Analytics:** JOIN, LEFT JOIN, GROUP BY, COUNT(DISTINCT ...), SUM(), AVG(), ROUND(), CASE, COALESCE()
- **Time-series analysis:** DATEDIFF(), DATE_FORMAT(), month-over-month growth
- **Advanced SQL:** common table expressions (CTEs), LAG(), ROW_NUMBER(), order-level aggregation and payment reconciliation

## Business questions

| Q | Business problem |
|---:|---|
| 01 | Top five customer states by delivered orders |
| 02 | Average delivery time by state |
| 03 | Late-delivered order count by state |
| 04 | Late-delivery percentage by state |
| 05 | Average delay among late orders by state |
| 06 | Top ten customers by delivered order count |
| 07 | Repeat-customer count and percentage |
| 08 | Cancellation count and cancellation rate by state |
| 09 | Product sales, freight, gross order value and average gross order value |
| 10 | Monthly product sales and delivered-order trend |
| 11 | Month-over-month sales growth, January 2017–August 2018 |
| 12 | Top ten product categories by sales with items sold |
| 13 | Top ten sellers by sales with order and item counts |
| 14 | State-wise sales, delivered orders and average order value excluding freight |
| 15 | Payment-method usage and payment value |
| 16 | Order-level reconciliation of gross item value and payments |
| 17 | Average review score for late versus on-time delivered orders |
| 18 | Top three product categories within each state using a window function |

## Repository structure

```text
Olist-Ecommerce-SQL-Analysis/
├── 01_customers_setup_and_validation.sql
├── 02_orders_setup_and_validation.sql
├── 03_products.sql
├── 04_sellers.sql
├── 05_order_items.sql
├── 06_order_payments.sql
├── 07_product_category_name_translation.sql
├── 08_order_reviews_setup_and_validation.sql
├── 09_business_analysis.sql
├── README.md
└── docs/
    ├── ER_Diagram.png
    ├── ER_Diagram.mmd
    ├── Key_Insights.png
    └── Business_Findings.md
```

## How to reproduce

1. Install MySQL 8.0 and open a connection in MySQL Workbench (or use a compatible MySQL client).
2. Download the eight source CSVs from the Olist dataset. Keep the original filenames and encoding.
3. In scripts 01–08, change the CSV root path `E:/olist_ecommerce_dataset/` to the actual location of your source files. The import settings match the line endings of the supplied files: LF for the core tables, CRLF for category translation and reviews. If your copy has different line endings, adapt the LINES TERMINATED BY setting.
4. Enable LOCAL INFILE on both the trusted local MySQL server and the client when required. Scripts 01–08 use `SET GLOBAL local_infile = 1;`, which requires appropriate privileges. If you cannot change global settings, ask the database administrator to configure local imports. Script 08 turns the setting off after importing; enable it only for a trusted local connection.
5. Execute scripts 01–08 in numeric order on a **fresh** database. Do not rerun setup or import scripts against an already populated Olist database. After each import, compare the row count with the dataset table above and inspect SHOW WARNINGS.
6. Open 09_business_analysis.sql, select olist_ecommerce, and run the 18 read-only queries individually or together.

For an existing database that already has the correct eight tables, skip steps 3–5 and execute only script 09. MySQL Workbench: use **Ctrl+Shift+O** to open an SQL script and **Ctrl+S** to save changes.

If a legacy category-translation import used LF on the original CRLF file, this read-only query can check for trailing carriage returns:

```sql
SELECT COUNT(*) AS translation_names_with_trailing_cr
FROM olist_ecommerce.product_category_name_translation
WHERE RIGHT(product_category_name_english, 1) = CHAR(13);
```

The final setup file uses the correct original line terminator.

## Validation and limitations

- Source row counts and declared primary-key uniqueness were cross-checked for all eight supplied CSVs; all six declared foreign-key relationships had zero orphan records.
- Nullable dates and comments are retained; the lateness calculation excludes delivered orders without comparable dates.
- DATEDIFF() measures calendar-day differences rather than hours; same-date deliveries are treated as on time.
- Order counts are distinct where item or payment rows could otherwise duplicate an order. Item and payment totals are aggregated separately before reconciliation to avoid join multiplication.
- The review analysis averages reviews within each order first. Payment-method order counts can overlap when an order uses multiple methods.
- Missing category translations fall back to the original Portuguese label; missing categories are labeled Unknown.
- Monthly growth is restricted to January 2017–August 2018, avoiding the sparse 2016 months. The study period is historical and not a complete 2018 calendar year.
- The documented figures were independently recomputed from the supplied CSVs using the SQL definitions. The scripts were structurally reviewed; this cross-check does not constitute a fresh execution of every script on the author's local MySQL server.

## Conclusion

The analysis highlights opportunities to improve delivery reliability in high-volume states, investigate payment reconciliation exceptions, plan assortment by regional demand, and study repeat-purchase behavior. Business decisions should be validated with more recent operational data and appropriate experiments.
