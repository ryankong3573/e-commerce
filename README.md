# Olist E-commerce Analysis

Are Olist's deliveries keeping up with its growth, and what do late orders have to do with bad reviews?

This project takes the public [Olist Brazilian e-commerce dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce), loads it into Snowflake, cleans and tests it with dbt, and connects the results to Power BI. It also includes a baseline model that predicts late deliveries.

## Key findings

**1. Sales grew quickly in 2017, then levelled off.**
Monthly revenue grew almost 9 times, from R$112K in January 2017 to a peak of R$988K in November 2017. In 2018 it stayed between about R$826K and R$978K.

![Monthly revenue and items sold](power_bi/images/monthly_revenue.png)

**2. Deliveries slipped twice, then recovered.**
Overall, 93.2% of orders arrived on time. The rate fell to 87.6% in November 2017, the busiest month, and to 81.0% in March 2018. From April to August 2018 it was back between 93% and 99%, with a similar number of orders, so order volume alone doesn't explain the drops.

![Orders and on-time rate by month](power_bi/images/on_time_deliveries.png)

*The on-time axis starts at 80%, so the drops look larger than they would on a full scale.*

**3. The later the order, the worse the review.**

![Share of 1-star reviews by how late the order was](power_bi/images/one_star_reviews.png)

| Delivery | Reviews | Average score | 1-star reviews |
|---|---|---|---|
| On time | 89,944 | 4.29 | 6.6% |
| 1-3 days late | 1,856 | 3.29 | 25.2% |
| 4-5 days late | 873 | 2.34 | 51.7% |
| 6-7 days late | 883 | 1.87 | 65.4% |
| Over a week late | 2,797 | 1.70 | 69.7% |

Only 7% of on-time orders get a 1-star review, compared with 70% of orders that arrive over a week late.

**4. Rio de Janeiro is the place to start.**

![Late orders in the ten states with the most late orders, red where the on-time rate is below 93.2%](power_bi/images/late_orders_by_state.png)

| State | Orders | Late orders | On-time rate |
|---|---|---|---|
| São Paulo (SP) | 40,494 | 1,820 | 95.5% |
| **Rio de Janeiro (RJ)** | **12,350** | **1,495** | **87.9%** |
| Minas Gerais (MG) | 11,354 | 519 | 95.4% |
| Bahia (BA) | 3,256 | 396 | 87.8% |

São Paulo has the most late orders because it has the most customers, but its on-time rate is above average. Rio has 13% of orders and 23% of all late orders.

## Recommendation

Fix deliveries to **Rio de Janeiro** first, then **Bahia**. Both have many orders and a rate well below average. If Rio only reached the overall average, about 660 fewer orders would have been late, which is around 10% of all late orders.

Alagoas (78.6%) and Maranhão (82.6%) have the lowest rates, but far fewer orders, so they are worth monitoring rather than fixing first.

## How it works

```mermaid
flowchart LR
    kaggle[Kaggle CSVs] -->|Python| raw[(Snowflake RAW_DATA)]
    raw -->|dbt| stg[Staging: clean and test]
    stg -->|dbt| marts[Marts: answer the questions]
    marts --> pbi[Power BI reports]
    stg -->|SQL| ml[Late-delivery model]
```

| Tool | Used for |
|---|---|
| Python | Downloading the dataset and loading it into Snowflake |
| Snowflake | Data warehouse |
| dbt | Cleaning, testing and modelling |
| Power BI | Charts for revenue, on-time deliveries and reviews |
| XGBoost, scikit-learn | Predicting late deliveries |

### dbt models

```mermaid
flowchart LR
    stg_orders --> fct_monthly_sales
    stg_orders_items --> fct_monthly_sales
    stg_customer --> fct_monthly_sales

    stg_orders --> on_time_deliveries
    stg_customer --> on_time_deliveries

    stg_orders --> fct_reviews_by_delivery
    stg_order_reviews --> fct_reviews_by_delivery

    stg_orders --> seller_performance
    stg_orders_items --> seller_performance
    stg_order_reviews --> seller_performance

    stg_orders --> fct_revenue_per_product
    stg_orders_items --> fct_revenue_per_product
    stg_products --> fct_revenue_per_product
```

| Mart | One row is | Answers |
|---|---|---|
| `fct_monthly_sales` | A state in a month | Are sales growing? |
| `on_time_deliveries` | A state in a month | Are deliveries keeping up, and where are they worst? |
| `fct_reviews_by_delivery` | A lateness group | Are late orders linked to worse reviews? |
| `seller_performance` | A seller | Which sellers do well on revenue, reviews and delivery? |
| `fct_revenue_per_product` | A product in a month | Which products earn the most? |

### Power BI reports

| File | Shows |
|---|---|
| [`monthly_revenue.pbix`](power_bi/models/monthly_revenue.pbix) | Revenue and items sold by month |
| [`on_time_deliveries.pbix`](power_bi/models/on_time_deliveries.pbix) | Orders and on-time rate by month |
| [`1 star reviews.pbix`](<power_bi/models/1 star reviews.pbix>) | Share of 1-star reviews by how late the order was |
| [`late_orders_by_state.pbix`](power_bi/models/late_orders_by_state.pbix) | Late orders in the ten states with the most, coloured by on-time rate |

Open them with Power BI Desktop.

## Late-delivery prediction

A baseline XGBoost model that predicts whether an order will arrive late, at the moment its payment is approved. The query is in [`query.sql`](ml_predictions/sql_table_query/query.sql) and the model is in [`main.ipynb`](ml_predictions/notebooks/main.ipynb).

- **Features:** distance between seller and customer, their states and coordinates, total weight, product category, days promised, and the month and weekday of approval
- **No future data:** carrier and delivery dates are left out, because they aren't known yet when payment is approved
- **Split by time:** it trains on the oldest 80% of about 96,400 orders and is tested on the newest 20%
- **Missing coordinates:** filled with the median of the same city and state. The few orders with no match are dropped

| Test result | Score |
|---|---|
| AUC | 0.73 |
| Recall, late orders | 35% |
| Precision, late orders | 9%, when 3.5% of test orders were late |

It does better than chance, but it misses most late orders and raises many false alarms, so it isn't ready for real use. The scores are also slightly optimistic, because the test set was used to decide when to stop training.

## Data cleaning and testing

**Cleaned in staging**
- Zip codes are padded to 5 digits, so leading zeros aren't lost
- City names are standardised by the `clean_city` macro, which removes accents, spaces and symbols
- Identical geolocation rows are removed
- `not_defined` payment types are changed to NULL
- Dates and prices are converted to the right types

**Tested in `models/staging/schema.yml`**
- Keys are unique and not null, including combined keys such as `order_id` + `order_item_id`
- IDs match between tables, for example every order item belongs to a real order
- Values are valid: order statuses, payment types, review scores from 1 to 5, and prices that aren't negative
- Three custom tests in `tests/generic` check date order, whole numbers, and cities that appear in more than one state

Tests for gaps in the raw data, such as missing product details, are set to `warn`, so they are reported without stopping the build.

## Definitions

- **Revenue** (`fct_monthly_sales`): product price of delivered orders, by month of purchase, excluding shipping
- **On time:** delivered on or before the estimated delivery date
- **Late:** delivered after the estimated delivery date

## Limitations

- Revenue is before returns, because the dataset has no return or refund data
- The link between late orders and low scores is a correlation. It doesn't prove that lateness caused every bad review
- 2016 is left out of the monthly trends because it has only 267 delivered orders

## Project structure

```
├── python_setup_scripts/       Download the data and load it into Snowflake
├── snowflake_setup_commands/   Create the warehouse, database and role
├── olist_dbt/
│   ├── models/staging/         Cleaned tables and their tests
│   ├── models/marts/           Tables that answer the questions
│   ├── macros/                 Reusable text cleaning
│   └── tests/generic/          Custom tests
├── ml_predictions/
│   ├── sql_table_query/        Builds the model's input table
│   └── notebooks/              Late-delivery model
└── power_bi/
    ├── models/                 Power BI reports
    └── images/                 Chart screenshots
```
