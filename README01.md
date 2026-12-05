# Olist E-Commerce Sales & Customer Analytics

An end-to-end data analytics portfolio project using the **Brazilian
E-Commerce Public Dataset by Olist**. The project combines Python,
PostgreSQL, customer RFM segmentation, and Power BI to analyse sales
performance, product categories, geographic revenue, delivery
operations, customer satisfaction, payment behaviour, and seller
concentration.

> **Project status:** Analysis and three-page Power BI dashboard
> completed. Documentation and final repository publishing are the next
> project steps.

------------------------------------------------------------------------

## Table of Contents

1.  [Project Overview](#project-overview)
2.  [Business Problem](#business-problem)
3.  [Business Questions](#business-questions)
4.  [Dataset](#dataset)
5.  [Tools and Technologies](#tools-and-technologies)
6.  [Project Workflow](#project-workflow)
7.  [Data Preparation and Cleaning](#data-preparation-and-cleaning)
8.  [Exploratory Data Analysis](#exploratory-data-analysis)
9.  [SQL Analysis](#sql-analysis)
10. [RFM Customer Segmentation](#rfm-customer-segmentation)
11. [Power BI Data Model](#power-bi-data-model)
12. [Power BI Dashboard](#power-bi-dashboard)
13. [Key Business Insights](#key-business-insights)
14. [Business Recommendations](#business-recommendations)
15. [Project Limitations and Data
    Notes](#project-limitations-and-data-notes)
16. [Repository Structure](#repository-structure)
17. [How to Reproduce the Project](#how-to-reproduce-the-project)
18. [Contact](#contact)

------------------------------------------------------------------------

## Project Overview

The objective of this project is to turn Olist's multi-table e-commerce
data into an analytical solution that helps explain:

-   Where revenue is generated across products and Brazilian states.
-   How revenue and order volumes change over time.
-   How delivery performance relates to customer review scores.
-   Which customers are high-value, recent, lapsed, or repeat buyers.
-   How revenue is distributed across sellers.
-   Which payment methods customers use most frequently.

The work follows a complete analytics workflow:

**Raw data → Data audit → Cleaning and integration → EDA → PostgreSQL
analysis → RFM segmentation → Power BI star schema → Interactive
dashboard → Business insights and recommendations.**

## Business Problem

An e-commerce marketplace needs a clearer understanding of its sales
performance and customer behaviour. Revenue totals alone do not explain
which categories and regions contribute most, whether delivery delays
affect customer satisfaction, or how much business depends on repeat
customers and a small group of sellers.

This project uses historical transaction and operational data to
identify those patterns and translate them into practical business
recommendations.

## Business Questions

1.  Which product categories generate the highest revenue?
2.  Which Brazilian states contribute most to revenue?
3.  How does monthly revenue change over time?
4.  What is the average order value?
5.  How long do orders take to reach customers, and how often are they
    late?
6.  Do late deliveries correspond with lower review scores?
7.  Which payment methods are most frequently recorded?
8.  What proportion of customers place more than one delivered order?
9.  Which RFM customer segments contribute the most revenue?
10. How concentrated is revenue among sellers?
11. Which states have the highest late-delivery rates?
12. How is customer revenue distributed across value deciles?

------------------------------------------------------------------------

## Dataset

**Source:** [Brazilian E-Commerce Public Dataset by Olist --
Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The source dataset contains nine related CSV files covering orders,
order items, customers, products, sellers, payments, reviews,
geolocation, and product-category translations. The data covers orders
placed from 2016 to 2018.

  -----------------------------------------------------------------------------
  Source file                               Purpose
  ----------------------------------------- -----------------------------------
  `olist_orders_dataset.csv`                Order status and purchase,
                                            approval, carrier,
                                            estimated-delivery and
                                            actual-delivery dates

  `olist_order_items_dataset.csv`           Products, sellers, item prices and
                                            freight values within orders

  `olist_customers_dataset.csv`             Customer identifiers, city, state
                                            and ZIP-code prefix

  `olist_products_dataset.csv`              Product category, dimensions,
                                            weight and photo information

  `olist_sellers_dataset.csv`               Seller identifiers and seller
                                            locations

  `olist_order_payments_dataset.csv`        Payment types, instalments and
                                            payment values

  `olist_order_reviews_dataset.csv`         Customer review scores and review
                                            comments

  `olist_geolocation_dataset.csv`           Latitude and longitude by ZIP-code
                                            prefix

  `product_category_name_translation.csv`   Portuguese-to-English
                                            product-category translation
  -----------------------------------------------------------------------------

The raw dataset is not included in this repository. Follow
[`data/README.md`](data/README.md) for download and placement
instructions. Check the dataset licence and terms on Kaggle before
reuse.

------------------------------------------------------------------------

## Tools and Technologies

  -----------------------------------------------------------------------
  Tool                                How it was used
  ----------------------------------- -----------------------------------
  Python                              Data cleaning, joins, feature
                                      engineering and analysis

  Pandas                              DataFrames, aggregation,
                                      missing-value checks and
                                      transformations

  NumPy                               Numerical calculations and
                                      conditional logic

  Matplotlib                          Exploratory charts

  Seaborn                             Statistical visualisations and
                                      correlation heatmap

  PostgreSQL                          Relational storage and SQL business
                                      analysis

  SQLAlchemy                          Python-to-PostgreSQL connection

  pgAdmin                             Database inspection and query
                                      execution

  Power BI Desktop                    Data modelling, DAX measures and
                                      interactive reporting

  Power Query                         Importing and preparing Power BI
                                      tables

  DAX                                 KPI calculations and time-based
                                      measures

  Git and GitHub                      Version control and project
                                      publishing

  Jupyter Notebook                    Reproducible Python analysis
  -----------------------------------------------------------------------

------------------------------------------------------------------------

## Project Workflow

### 1. Data audit

The nine source tables were loaded and inspected for:

-   Row and column counts.
-   Column names and data types.
-   Missing values.
-   Duplicate records.
-   Order-status distribution.
-   Purchase-date range.
-   One-to-many relationships between orders and related tables.

The geolocation dataset contains approximately one million records and
repeated ZIP-code prefixes. Repeated order IDs in payment and review
data were treated carefully because they can represent multiple records
for one order rather than duplicate transactions.

### 2. Data cleaning and integration

The cleaning notebook creates a delivered-order analytical dataset.

Key preparation decisions:

-   Converted order timestamps to datetime values.
-   Retained successfully delivered orders for the main revenue and
    delivery analysis.
-   Removed delivered orders without an actual customer-delivery
    timestamp before calculating delivery duration.
-   Aggregated payment records to one row per order:
    -   First recorded `payment_type`
    -   Maximum `payment_installments`
    -   Sum of `payment_value`
-   Aggregated reviews to one row per order using the mean review score.
-   Aggregated geolocation records by ZIP-code prefix using mean
    latitude and longitude.
-   Corrected the misspelled product columns `product_name_lenght` and
    `product_description_lenght`.
-   Merged order items with orders, customers, products, English
    category translations, sellers, aggregated payments and aggregated
    reviews.
-   Replaced missing English category values with `unknown`.
-   Removed records with negative delivery durations.
-   Checked the final item-level row count and duplicate order-item
    combinations.

Aggregating payment and review data before merging is important: joining
several payment or review rows directly to item rows can multiply
records and distort revenue calculations.

### 3. Feature engineering

The master dataset includes the following analytical fields:

  -----------------------------------------------------------------------
  Feature                             Definition / purpose
  ----------------------------------- -----------------------------------
  `revenue`                           Item-level product revenue, based
                                      on `price`

  `delivery_days`                     Calendar-day difference between
                                      purchase timestamp and actual
                                      customer-delivery timestamp

  `delay_days`                        Calendar-day difference between
                                      actual delivery date and estimated
                                      delivery date

  `is_late`                           Boolean indicator: `True` when
                                      `delay_days > 0`

  `year_month`                        Purchase month in `YYYY-MM` format

  `weekday`                           Weekday of the purchase timestamp
  -----------------------------------------------------------------------

**Revenue definition:** Revenue in this project is calculated from item
`price`. It excludes freight and should not be interpreted as profit,
net revenue, or total customer payment value.

### 4. Master dataset

The consolidated dataset is saved as:

`data/olist_master.csv`

  Validation item                                                          Result
  -------------------------------------------------- ----------------------------
  Master rows                                                             110,189
  Master columns                                                               40
  Unique delivered orders                                                  96,470
  Unique customers represented in delivered orders                         93,350
  Unique order-item combinations                                          110,189
  Purchase-date range                                  15 Sep 2016 -- 29 Aug 2018

The master table is at **order-item grain**: an order containing
multiple products appears on multiple rows. Order-level KPIs such as
order count, delivery time, and delivery-status counts therefore use
distinct orders or an order-level aggregation.

------------------------------------------------------------------------

## Exploratory Data Analysis

The EDA notebook analyses revenue, product categories, states, payments,
prices, freight, delivery, reviews, seller concentration and numerical
correlations.

### Revenue and monthly trends

-   Total item-price revenue: **R\$13,220,248.93**.
-   Delivered orders: **96,470**.
-   Average order value: **R\$137.04**.
-   November 2017 was the highest-revenue month, generating
    **R\$987,648.07** across **7,288 orders**.
-   November 2017 recorded **52.36%** month-on-month revenue growth.
-   Revenue declined **26.49%** in December 2017 and **12.48%** in June
    2018.

The first and last months in the dataset are partial periods. September
2016 and December 2016 have very low recorded activity, so growth
percentages around those months should be interpreted cautiously.

### Product category performance

Top 10 categories by item-price revenue:

    Rank Product category            Revenue (R\$)
  ------ ------------------------- ---------------
       1 Health & Beauty              1,233,131.72
       2 Watches & Gifts              1,165,898.98
       3 Bed, Bath & Table            1,023,434.76
       4 Sports & Leisure               954,673.55
       5 Computers & Accessories        888,613.62
       6 Furniture & Decor              711,927.69
       7 Housewares                     615,628.69
       8 Cool Stuff                     610,204.10
       9 Auto                           578,849.35
      10 Toys                           471,097.49

The top 10 categories together generated **R\$8,253,459.95**, equal to
**53.46%** of total revenue.

### Geographic revenue

    Rank Customer state           Revenue (R\$)   Revenue share
  ------ ---------------------- --------------- ---------------
       1 SP -- São Paulo           5,066,562.98          38.32%
       2 RJ -- Rio de Janeiro      1,759,651.13          13.31%
       3 MG -- Minas Gerais        1,552,481.83          11.74%

The three largest states contribute **63.38%** of total item-price
revenue.

### Payment behaviour

The Python EDA uses the order-level payment type retained in the master
dataset after payment aggregation.

  Payment type     Orders    Share
  -------------- -------- --------
  Credit card      73,213   75.89%
  Boleto           19,191   19.89%
  Voucher           2,582    2.68%
  Debit card        1,483    1.54%

The recorded instalment count has a mean of **2.93**, a median of **2**,
and a maximum of **24**. The SQL payment query uses payment-table
records and therefore has a transaction-level denominator; its
percentages should not be directly compared with the order-level
percentages above.

### Product price and freight

-   Average item price: **R\$120.65**.
-   Median item price: **R\$74.99**.
-   75th percentile item price: **R\$134.90**.
-   Average freight-to-item-price ratio: **32.08%**.
-   Median freight-to-item-price ratio: approximately **23.18%**.

The freight ratio has a long upper tail, with a maximum of approximately
26.24 times the item price. This may reflect unusually high shipping
costs on low-priced items or data outliers, so the average should be
interpreted alongside the median and distribution.

### Delivery performance

Delivery status is determined by comparing actual customer-delivery date
with the estimated delivery date.

  Delivery status         Orders   Share of delivered orders
  ----------------- ------------ ---------------------------
  Early                   88,644                      91.89%
  On-time                  1,292                       1.34%
  Late                     6,534                       6.77%
  **Total**           **96,470**                 **100.00%**

-   Average delivery duration: **12.09 days**.
-   Late-delivery rate: **6.77%**.
-   On-time or early delivery rate: **93.23%**.

### Customer reviews

-   Average review score: **4.16 / 5**.
-   Five-star reviews: **56,697**.
-   One-star reviews: **9,312**.

The order-level comparison of review scores by lateness shows:

  Delivery grouping     Average review score
  ------------------- ----------------------
  Early / on-time                   4.29 / 5
  Late                              2.27 / 5
  Difference                     2.02 points

This is an association in the analysed data, not proof that delivery
delay alone caused the lower review score.

### Seller concentration

-   Total sellers represented: **2,970**.
-   Top 10% of sellers: **297**.
-   Revenue generated by the top 10%: **R\$8,872,848.08**.
-   Share of total revenue generated by the top 10%: **67.12%**.

### Correlation analysis

The notebook calculates correlations for item price, freight value,
product weight, delivery duration, delay days and review score.

  Variable pair                        Correlation
  ---------------------------------- -------------
  Freight value and product weight           +0.61
  Delivery days and review score             -0.30
  Delay days and review score                -0.23
  Price and freight value                    +0.41

Correlation describes the strength and direction of a linear
relationship. It does not establish causation.

------------------------------------------------------------------------

## SQL Analysis

The PostgreSQL work loads and validates eight analytical tables:

-   `orders`
-   `order_items`
-   `customers`
-   `products`
-   `sellers`
-   `payments`
-   `reviews`
-   `categories`

The project uses joins, aggregations, Common Table Expressions (CTEs),
date functions, `LAG()`, window functions, `RANK()`, `NTILE()` and
conditional aggregation.

The SQL analysis covers these business questions:

  -----------------------------------------------------------------------
  Query area                          Business question / technique
  ----------------------------------- -----------------------------------
  Overall KPIs                        Revenue, distinct orders, distinct
                                      customers and average order value

  Monthly revenue                     Revenue by month and month-on-month
                                      growth using `LAG()`

  Top categories                      Highest-revenue product categories

  State revenue                       Revenue and distinct orders by
                                      customer state

  Category by state                   Top five categories within each
                                      state using `RANK()`

  Seller performance                  Top 10 sellers by item-price
                                      revenue

  Delivery by state                   Average delivery duration and
                                      late-delivery percentage

  Delivery and reviews                Average review score by delivery
                                      status

  Payment mix                         Payment-record counts and
                                      payment-type share

  Repeat customers                    One-time versus repeat buyers using
                                      `customer_unique_id`

  Cumulative revenue                  Running revenue using a window sum

  Customer acquisition                First delivered-purchase month by
                                      customer

  Customer value deciles              Customer lifetime item-price
                                      revenue ranked with `NTILE(10)`
  -----------------------------------------------------------------------

The SQL file is available in the `sql/` directory. Review the script
before running it as a single batch: the uploaded working copy contains
repeated/incomplete draft fragments around the state-level delivery
query and a trailing query-template section. The final complete
state-level delivery query is included, but those draft fragments should
be removed from the published execution script.

------------------------------------------------------------------------

## RFM Customer Segmentation

RFM analysis is performed in `02_rfm_segmentation.ipynb` using
`customer_unique_id`, which identifies the same customer across
different order-specific customer IDs.

### RFM definitions

-   **Recency (R):** Number of days since the customer's most recent
    delivered-order purchase, relative to the snapshot date.
-   **Frequency (F):** Number of distinct delivered orders placed by the
    customer.
-   **Monetary (M):** Sum of item-price revenue generated by the
    customer.

The snapshot date used by the notebook is **30 August 2018**.

### Scoring approach

-   Recency is divided into five quantile groups. More recent customers
    receive higher scores.
-   Monetary value is divided into five quantile groups using ranked
    monetary values.
-   Frequency uses fixed bins because most customers have only one
    delivered order:
    -   1 order → Frequency score 1
    -   2 orders → Frequency score 2
    -   More than 2 orders → Frequency score 3

### Segment rules

  Segment             Rule used in the notebook
  ------------------- ----------------------------------------------
  Repeat Buyers       Frequency score is 2 or higher
  High-Value Recent   Monetary score ≥ 4 and Recency score ≥ 3
  High-Value Lapsed   Monetary score ≥ 4, but not classified above
  Recent Low-Value    Recency score ≥ 4, but not classified above
  Lapsed Low-Value    All remaining customers

### RFM segment results

  Segment                Customers       Revenue (R\$)   Revenue share
  ------------------- ------------ ------------------- ---------------
  High-Value Recent         21,460        5,608,544.89           42.4%
  High-Value Lapsed         13,744        3,806,282.38           28.8%
  Lapsed Low-Value          33,644        1,872,101.73           14.2%
  Recent Low-Value          21,701        1,204,911.18            9.1%
  Repeat Buyers              2,801          728,408.75            5.5%
  **Total**             **93,350**   **13,220,248.93**      **100.0%**

Repeat buyers represent **3.00%** of the 93,350 customers in the RFM
dataset.

The notebook also ranks customers by monetary value and calculates the
revenue contribution of the top 15%: **R\$6,572,797.95**, or **49.72%**
of customer revenue. This is the notebook-derived result. The Power BI
screenshot displays a different top-15% figure (58.7%), so that card's
DAX and filter context should be reconciled before treating it as final.

------------------------------------------------------------------------

## Power BI Data Model

Four CSV files were exported for the Power BI model:

  ------------------------------------------------------------------------
  Table                                         Rows Role
  --------------------- ---------------------------- ---------------------
  `fact_sales`                               110,189 Transaction /
                                                     order-item fact table

  `dim_customers`                             96,096 Customer attributes,
                                                     geography and RFM
                                                     segment

  `dim_products`                              32,214 Product and category
                                                     attributes

  `dim_sellers`                                2,970 Seller attributes and
                                                     location
  ------------------------------------------------------------------------

A DAX date table named `dim_date` was also created in Power BI.

### Star-schema relationships

The dimension tables filter the fact table through one-to-many
relationships:

-   `dim_customers[customer_unique_id]` →
    `fact_sales[customer_unique_id]`
-   `dim_products[product_id]` → `fact_sales[product_id]`
-   `dim_sellers[seller_id]` → `fact_sales[seller_id]`
-   `dim_date[Date]` → `fact_sales[order_date]`

The fact table is at order-item grain. Measures for orders and
order-level delivery/review outcomes should count or aggregate by
distinct `order_id` to avoid overweighting orders containing multiple
items.

### Customer-count interpretation

The RFM dataset contains **93,350 customers** represented in the
delivered-order master dataset. The exported customer dimension contains
**96,096 unique customer records** from the customer source table. The
dimension has **2,746 rows without an RFM segment**, because those
customers are not represented in the delivered-order RFM analysis.

Use the correct population for each KPI and label it clearly. Do not
treat the two customer counts as interchangeable.

------------------------------------------------------------------------

## Power BI Dashboard

The report contains three interactive pages with Year, Category and
State slicers.

### Page 1 -- Overview

Focuses on overall business performance:

-   Total Revenue
-   Total Orders
-   Total Customers
-   Average Order Value
-   Monthly Revenue Trend
-   Top 10 Categories by Revenue
-   State-wise Revenue
-   Key Business Insights

(dashboard/screenshots/01_overview.png)

### Page 2 -- Delivery & Reviews

Focuses on logistics and customer satisfaction:

-   Average Delivery Days
-   Late Delivery Rate
-   Average Review Score
-   On-time / Early Delivery Rate
-   Delivery Time Distribution
-   Delivery Status distribution
-   Average Review by Delivery Status
-   State-wise Late Delivery Percentage
-   Business Insights

(dashboard/screenshots/02_delivery_reviews.png)

### Page 3 -- Customers & Sellers

Focuses on customer value and seller performance:

-   Total Customers
-   Repeat Customers and Repeat Rate
-   Average Seller-wise Revenue
-   Total Sellers
-   Customer Segment Distribution
-   Customer Segment-wise Revenue
-   Top 10 Sellers
-   State-wise Seller Count
-   Business Insights

(dashboard/screenshots/03_customers_sellers.png)

**Screenshot setup:** Save the three report screenshots in
`dashboard/screenshots/` using the filenames shown above so the images
render correctly on GitHub.

### Important Power BI validation notes

Before publishing the final report, reconcile these displayed values:

1.  The Overview page shows 93,350 customers, while the Customers &
    Sellers page shows 96,096. These represent different populations in
    the exported model.
2.  The RFM notebook calculates a top-15% customer revenue contribution
    of 49.72%, while the dashboard card shows 58.7%. Validate the DAX
    ranking, filters and denominator.
3.  The delivery status percentages should use the same distinct-order
    denominator: Early 91.89%, On-time 1.34%, and Late 6.77%. On-time
    plus Early equals 93.23%.

------------------------------------------------------------------------

## Key Business Insights

1.  **Product category concentration:** Health & Beauty generated
    R\$1.23M, followed by Watches & Gifts at R\$1.17M and Bed, Bath &
    Table at R\$1.02M. The top 10 categories contributed 53.46% of
    revenue.

2.  **Geographic concentration:** São Paulo generated R\$5.07M (38.32%
    of revenue). São Paulo, Rio de Janeiro and Minas Gerais together
    contributed 63.38%.

3.  **Delivery and satisfaction:** Late orders received an average
    review score of 2.27/5, compared with 4.29/5 for early/on-time
    orders, a difference of 2.02 points.

4.  **Delivery performance:** 6.77% of delivered orders were late, while
    93.23% were early or on time. Average delivery duration was 12.09
    days.

5.  **Repeat purchasing:** Only 2,801 of 93,350 RFM customers (3.00%)
    placed more than one delivered order.

6.  **High-value customer segments:** High-Value Recent and High-Value
    Lapsed customers generated R\$9.41M combined, approximately 71.21%
    of RFM customer revenue.

7.  **Seller concentration:** The top 10% of sellers generated 67.12% of
    seller revenue, indicating substantial concentration among a
    relatively small seller group.

8.  **Payment preference:** Credit card was the most frequently recorded
    order-level payment type, accounting for 75.89% of orders in the
    Python EDA.

9.  **Freight relationship:** Freight value and product weight had a
    positive correlation of 0.61. Freight charges averaged 32.08% of
    item price, with a skewed distribution.

10. **Monthly performance:** November 2017 was the strongest month, with
    R\$987.65K revenue and 7,288 orders.

------------------------------------------------------------------------

## Business Recommendations

  -----------------------------------------------------------------------
  Finding                 Recommended action      Business measure to
                                                  monitor
  ----------------------- ----------------------- -----------------------
  Late orders receive     Investigate carriers,   Late-delivery rate and
  lower reviews           routes and operational  average review score
                          causes of late          
                          deliveries; prioritise  
                          states with high late   
                          rates                   

  Repeat customer rate is Test loyalty benefits,  Repeat customer rate
  3.00%                   personalized product    and repeat-customer
                          recommendations and     revenue
                          post-purchase campaigns 

  High-value segments     Retain recent           Segment retention and
  contribute 71.21% of    high-value customers    segment revenue
  revenue                 and run reactivation    
                          campaigns for lapsed    
                          high-value customers    

  Top 10% of sellers      Maintain strategic      Seller revenue
  generate 67.12% of      seller relationships    concentration and
  revenue                 while developing the    active seller
                          wider seller base       performance

  Top 10 categories       Prioritise availability Category revenue, order
  generate 53.46% of      and targeted campaigns  volume and category
  revenue                 for leading categories; share
                          test opportunities in   
                          smaller categories      

  Revenue is concentrated Protect service levels  State revenue share,
  in a few states         in major markets and    customer growth and
                          assess expansion        delivery performance
                          opportunities in        
                          lower-revenue states    

  Freight averages 32.08% Review high             Freight-to-price ratio
  of item price           freight-to-price cases  and order conversion
                          by product, seller and  
                          region                  
  -----------------------------------------------------------------------

These are recommendations derived from historical patterns in the
dataset. They are proposed actions, not measured outcomes from an
implemented business programme.

------------------------------------------------------------------------

## Project Limitations and Data Notes

-   **Historical period:** The dataset covers September 2016 to August
    2018 and does not represent current marketplace conditions.
-   **Delivered-order scope:** The master dataset used for the main
    revenue, delivery and RFM analysis focuses on delivered orders.
    Findings should not be generalised to cancelled, unavailable or
    undelivered orders.
-   **Revenue measure:** Revenue is the sum of item prices. Freight is
    analysed separately; product cost, operating expenses and margin are
    not available. Profitability cannot be calculated.
-   **Item-level grain:** The master and fact tables contain one row per
    order item. Order-level metrics must use distinct orders or an
    order-level aggregation.
-   **Customer populations:** The customer dimension has 96,096 unique
    source customers, while the delivered-order RFM population has
    93,350. The 2,746 customer-dimension rows without a segment should
    not be assigned an RFM segment without additional analysis.
-   **Payment aggregation:** The Python master dataset keeps the first
    recorded payment type and maximum instalment count per order while
    summing payment value. This is a simplifying order-level
    representation when an order has multiple payment records.
-   **Review aggregation:** Reviews are averaged to one record per order
    for the master dataset.
-   **Correlation:** Correlation results indicate association, not
    causation.
-   **Partial months:** The first and last observed months are
    incomplete and can distort month-on-month comparisons.
-   **Dashboard reconciliation:** The customer-count and top-15%-revenue
    differences described above should be resolved before presenting
    those particular dashboard cards as final.

------------------------------------------------------------------------

## Repository Structure

The following is the intended GitHub repository layout. Keep large raw
and generated CSV datasets local rather than committing them.

``` text
ecommerce-sales-customer-analytics/
│
├── data/
│   ├── README.md
│   └── olist/                         # Downloaded source CSVs (not committed)
│
├── notebooks/
│   ├── 01_cleaning_eda.ipynb
│   └── 02_rfm_segmentation.ipynb
│
├── sql/
│   └── analysis_queries.sql
│
├── dashboard/
│   ├── olist_ecommerce.pbix
│   └── screenshots/
│       ├── 01_overview.png
│       ├── 02_delivery_reviews.png
│       └── 03_customers_sellers.png
│
├── .env                               # Local credentials only; never commit
├── .gitignore
├── README.md
└── requirements.txt
```

Generated files such as `olist_master.csv`, `rfm_segments.csv`,
`fact_sales.csv` and the dimension CSVs are produced during the workflow
and are not required to be committed. The `.gitignore` file excludes CSV
files under `data/` and `.env`.

------------------------------------------------------------------------

## How to Reproduce the Project

### 1. Clone the repository

``` bash
git clone https://github.com/chandrakant-nc/ecommerce-sales-customer-analytics.git
cd ecommerce-sales-customer-analytics
```

### 2. Create and activate a Python environment

Windows:

``` bash
python -m venv .venv
.venv\Scripts\activate
```

macOS / Linux:

``` bash
python3 -m venv .venv
source .venv/bin/activate
```

### 3. Install dependencies

``` bash
pip install -r requirements.txt
```

### 4. Download the Olist dataset

Download the [Olist Brazilian E-Commerce dataset from
Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce),
extract the nine CSV files and place them in:

``` text
data/olist/
```

See [`data/README.md`](data/README.md) for the file list and download
instructions.

### 5. Run the notebooks

Start Jupyter:

``` bash
jupyter notebook
```

Run the notebooks in order:

1.  `notebooks/01_cleaning_eda.ipynb`
    -   Loads and audits the source data.
    -   Cleans and merges the tables.
    -   Creates analytical features.
    -   Performs EDA.
    -   Exports `data/olist_master.csv`.
2.  `notebooks/02_rfm_segmentation.ipynb`
    -   Loads the master dataset.
    -   Calculates Recency, Frequency and Monetary values.
    -   Scores and assigns customer segments.
    -   Exports `data/rfm_segments.csv`.

### 6. Set up PostgreSQL

Create a PostgreSQL database named `ecommerce`, configure local
connection credentials using environment variables, and load the
required source tables.

Do not place real passwords in notebooks or commit a `.env` file. Keep
credentials local and use a safe example file containing placeholders if
configuration documentation is needed.

Open the SQL script in pgAdmin or another PostgreSQL client after
reviewing and cleaning the draft fragments described in the SQL Analysis
section.

### 7. Build or open the Power BI report

Use the exported fact and dimension tables to create the star schema
described above. Open `dashboard/olist_ecommerce.pbix` in Power BI
Desktop to explore the completed report.

------------------------------------------------------------------------

## Contact

**Author:** NC Chandrakant
**GitHub:** (https://github.com/chandrakant-nc)
**LinkedIn:** (https://www.linkedin.com/in/nc-chandrakant-743688272/)

------------------------------------------------------------------------

## Acknowledgements

Dataset provided by [Olist on
Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).
This project is an independent learning and portfolio analysis using the
public dataset.
