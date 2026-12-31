# Business Findings & Recommendations

**Project:** Olist E-Commerce Sales & Operations Analysis — MySQL  
**Scope:** historical Brazilian e-commerce data, September 2016–October 2018  
**Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The results below use the 18 SQL question definitions and were independently recomputed from the eight supplied CSV files. Unless otherwise specified, sales and payment analyses cover successfully delivered orders.

## 1. Order delivery and geographic performance (Q01–Q05)

| KPI | Result |
|---|---:|
| All orders | 99,441 |
| Delivered | 96,478 (97.02%) |
| Delivered with valid actual and estimated dates | 96,470 |
| Late, by calendar day | 6,534 (6.77%) |

| Customer state | Delivered orders | Valid-date orders | Avg. delivery days | Late orders | Late rate | Avg. delay among late orders |
|---|---:|---:|---:|---:|---:|---:|
| São Paulo (SP) | 40,501 | 40,494 | 8.70 | 1,820 | 4.49% | 8.33 |
| Rio de Janeiro (RJ) | 12,350 | 12,350 | 15.24 | 1,495 | 12.11% | 13.52 |
| Alagoas (AL) | 397 | 397 | 24.50 | 85 | 21.41% | 9.54 |

**Finding:** SP has the largest delivered-order volume and the fastest average delivery time. AL has the highest percentage of late deliveries, but RJ combines a materially elevated late rate with a much larger number of affected customers. Amapá (AP) had an average late delay of 72.50 days, but that estimate is based on only two late orders.

**Recommendation:** Investigate RJ first where the objective is to improve a high-rate, high-volume delivery problem. Also target preventable delays in SP for absolute impact, and investigate AL's relatively high rate. Analyze carrier, seller, route and promised-delivery performance before assigning causes. Monitor both late-order counts and late rates.

## 2. Customer behavior and cancellations (Q06–Q08)

| Metric | Result |
|---|---:|
| Distinct customers with delivered orders | 93,358 |
| Customers with more than one delivered order | 2,801 |
| Observed repeat-customer rate | 3.00% |
| Largest delivered-order count for a customer | 15 |
| Canceled orders (all orders as denominator) | 625 |
| Overall cancellation rate | 0.63% |

Roraima (RR) had a 2.17% cancellation rate, representing only 1 cancellation out of 46 orders. SP had 327 cancellations out of 41,746 orders (0.78%), a larger absolute operational burden.

**Recommendation:** Test post-purchase engagement and targeted repeat-purchase offers, then measure their incremental effect. Analyze cancellation reasons in SP and other high-volume states; avoid ranking performance by percentages alone when sample sizes are small. The observed repeat rate does not measure customer lifetime retention.

## 3. Sales and monthly performance (Q09–Q11)

| Metric (BRL) | Result |
|---|---:|
| Product sales (item prices) | R$ 13,221,498.11 |
| Freight charges | R$ 2,198,275.64 |
| Gross order value | R$ 15,419,773.75 |
| Average gross order value | R$ 159.83 |

The delivered orders contained 110,197 item rows. Freight made up 14.26% of gross order value.

| Purchase month | Product sales | MoM growth |
|---|---:|---:|
| October 2017 | R$ 648,247.65 | 6.73% |
| November 2017 | R$ 987,765.37 | 52.37% |
| December 2017 | R$ 726,033.19 | -26.50% |
| January 2018 | R$ 924,645.00 | 27.36% |
| August 2018 | R$ 838,576.64 | -3.38% |

**Finding:** November 2017 recorded the highest delivered product sales month in the observed series, followed by a sharp decline in December. The dataset does not establish the cause of the peak.

**Recommendation:** Examine campaign calendars, product mix, seller capacity and delivery demand around the peak before planning future promotions. Use the monthly sales trend to forecast operational workload, not profit. The MoM query restricts its analysis to January 2017 through August 2018; remaining 2016 and 2018 observations are sparse or incomplete.

## 4. Product, seller and regional sales performance (Q12–Q14, Q18)

### Five leading product categories

| Category | Items sold | Product sales |
|---|---:|---:|
| health_beauty | 9,465 | R$ 1,233,131.72 |
| watches_gifts | 5,859 | R$ 1,166,176.98 |
| bed_bath_table | 10,953 | R$ 1,023,434.76 |
| sports_leisure | 8,431 | R$ 954,852.55 |
| computers_accessories | 7,644 | R$ 888,724.61 |

The leading seller by delivered product sales was based in SP: R$ 226,987.93 across 1,124 distinct delivered orders and 1,148 item rows.

### Leading customer states by product sales

| State | Delivered orders | Product sales | Avg. order value excluding freight |
|---|---:|---:|---:|
| SP | 40,501 | R$ 5,067,633.16 | R$ 125.12 |
| RJ | 12,350 | R$ 1,759,651.13 | R$ 142.48 |
| MG | 11,354 | R$ 1,552,481.83 | R$ 136.73 |

Regional category rankings differ. For example, SP's leading category is bed_bath_table, RJ's is watches_gifts, and AL's is health_beauty. Q18 returns 81 rows (three categories per customer state).

**Recommendation:** Align inventory, category promotions and seller-support initiatives with regional demand. Investigate margin and operational capacity before prioritizing revenue alone. Category sales exclude freight, and each item row represents an item position rather than a separate order.

## 5. Payment methods and reconciliation (Q15–Q16)

| Payment type | Payment records | Distinct delivered orders | Payment value |
|---|---:|---:|---:|
| credit_card | 74,586 | 74,304 | R$ 12,101,094.88 |
| boleto | 19,191 | 19,191 | R$ 2,769,932.58 |
| voucher | 5,493 | 3,679 | R$ 343,013.19 |
| debit_card | 1,486 | 1,485 | R$ 208,421.12 |

Credit cards represent 78.46% of delivered-order payment value. Distinct order counts by payment method are not additive because an order can have multiple payment methods.

### Reconciliation results

| Metric | Result |
|---|---:|
| Delivered orders with both item and payment data | 96,477 |
| Gross order value of compared orders | R$ 15,419,630.29 |
| Actual payment value of compared orders | R$ 15,422,461.77 |
| Net payment minus gross value | R$ 2,831.48 |
| Orders with absolute difference > R$ 0.01 | 299 (0.31%) |
| Delivered orders missing an item or payment match | 1 |

**Finding:** Most comparable orders reconcile within the selected one-cent tolerance; 299 require investigation. A net difference can hide offsetting individual discrepancies, so mismatch count matters as well.

**Recommendation:** Inspect flagged orders against the underlying item and payment records. Verify discounts, vouchers, rounding, adjustments and data completeness before deciding on a cause. The discrepancies do not establish fraud or financial loss. Item and payment totals must be aggregated per order separately before joining, avoiding many-to-many multiplication.

## 6. Delivery experience and customer satisfaction (Q17)

| Delivery status | Reviewed orders | Review records | Avg. order review score |
|---|---:|---:|---:|
| On-Time Delivery | 89,443 | 89,944 | 4.29 / 5 |
| Late Delivery | 6,381 | 6,409 | 2.27 / 5 |

A late reviewed order scores about 2.02 points lower on average. Multiple reviews are first averaged within each order, ensuring that orders with multiple review records do not receive disproportionate weight.

**Recommendation:** Prioritize delivery reliability and proactive communication when delays arise. Track review scores alongside delivery metrics, then compare results after improvements. This historical comparison is descriptive; it does not prove that delay alone caused lower scores.

## 7. Data quality and interpretation

- All eight CSV row counts and declared primary-key uniqueness were checked. All six declared foreign-key links had zero orphan source records.
- The orders file contains 160 missing approval dates, 1,783 missing carrier-delivery dates and 2,965 missing customer-delivery dates. Eight delivered orders have no actual delivery date and are excluded from late-rate calculations.
- No order has a recorded customer-delivery timestamp earlier than purchase.
- 610 products have no category. Two nonempty Portuguese category names have no matching English translation. The queries use a LEFT JOIN and COALESCE so these items are not lost.
- The dataset records orders from 2016 to 2018; its latest purchase date is October 17, 2018. The year 2018 is incomplete.
- A one-day lateness threshold uses calendar dates (DATEDIFF > 0); same-calendar-day deliveries are treated as on time.
- Gross value includes freight; it is not net revenue, profit or necessarily the same as payment value.
- The eight-table analysis excludes geolocation data. Findings should not be generalized to present-day market performance without more recent data.

## Suggested priority

1. **Delivery operations:** investigate high-volume delayed orders in RJ and SP and monitor both late rate and affected customer count.
2. **Customer experience:** investigate the large review-score gap between late and on-time orders.
3. **Revenue operations:** reconcile the 299 flagged orders and monitor payment-value differences.
4. **Commercial planning:** use regional category demand and monthly seasonality to guide testable assortment and demand-planning decisions.
5. **Retention:** test interventions designed to increase repeat purchasing; evaluate effects with suitable control groups.
