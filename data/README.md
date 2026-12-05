# Data Documentation – Olist E-Commerce Analytics

## 1. Dataset Overview

This project uses the **Brazilian E-Commerce Public Dataset by Olist**, available on Kaggle.

**Dataset Source:**  
https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

The dataset contains historical e-commerce transactions and related information, including orders, customers, products, sellers, payments, reviews and geolocation.

The data covers orders placed between September 2016 and August 2018.

## 2. Raw Dataset Files

The project uses the following nine CSV files:

| File Name | Description |
|---|---|
| olist_orders_dataset.csv | Order details, status and timestamps |
| olist_order_items_dataset.csv | Products, sellers, prices and freight |
| olist_customers_dataset.csv | Customer IDs and geographic information |
| olist_products_dataset.csv | Product attributes and categories |
| olist_sellers_dataset.csv | Seller IDs and locations |
| olist_order_payments_dataset.csv | Payment types, values and installments |
| olist_order_reviews_dataset.csv | Customer review scores and comments |
| olist_geolocation_dataset.csv | ZIP-code prefixes, latitude and longitude |
| product_category_name_translation.csv | Portuguese-to-English category translation |

## 3. Folder Structure

After downloading and extracting the dataset, arrange the files as follows:

```text
data/
│
├── README.md
│
├── olist/
│   ├── olist_orders_dataset.csv
│   ├── olist_order_items_dataset.csv
│   ├── olist_customers_dataset.csv
│   ├── olist_products_dataset.csv
│   ├── olist_sellers_dataset.csv
│   ├── olist_order_payments_dataset.csv
│   ├── olist_order_reviews_dataset.csv
│   ├── olist_geolocation_dataset.csv
│   └── product_category_name_translation.csv
│
├── olist_master.csv
│
├── rfm_segments.csv
│
└── powerbi/
    ├── fact_sales.csv
    ├── dim_customers.csv
    ├── dim_products.csv
    └── dim_sellers.csv
```

## 4. Data Processing

The raw CSV files are loaded and processed using Python and Pandas.

The data preparation workflow includes:

- Auditing missing values and duplicate records.
- Converting date columns into datetime format.
- Filtering delivered orders for the main analytical dataset.
- Aggregating payment and review records at order level.
- Combining orders, customers, products, sellers and other related tables.
- Creating revenue, delivery duration and delivery delay features.
- Calculating customer-level RFM metrics.
- Exporting cleaned datasets for SQL analysis and Power BI.

## 5. Generated Datasets

| Output File | Purpose |
|---|---|
| olist_master.csv | Consolidated item-level analytical dataset |
| rfm_segments.csv | Customer-level RFM scores and segments |
| fact_sales.csv | Power BI transaction fact table |
| dim_customers.csv | Customer dimension with RFM segments |
| dim_products.csv | Product dimension |
| dim_sellers.csv | Seller dimension |

These files are generated during the project workflow and are not required to be committed to GitHub.

## 6. Download Instructions

1. Visit the official Kaggle dataset page:  
   https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

2. Download the dataset ZIP file.

3. Extract the archive.

4. Create the folder `data/olist/` in the project directory.

5. Place all nine original CSV files inside `data/olist/`.

6. Run the Python notebooks in the `notebooks/` folder to generate the cleaned and analytical datasets.

## 7. Important Notes

- Raw dataset files are not included in this GitHub repository because of their size.
- Download the original dataset from Kaggle before running the notebooks.
- Generated CSV files are excluded from Git version control.
- Do not store database passwords, API keys or other sensitive credentials in this folder.
- Revenue in the analytical dataset is based on product item prices and excludes freight charges.

---

**Dataset Credit:** Olist – Brazilian E-Commerce Public Dataset, published on Kaggle.

This project is developed for educational, analytical and portfolio purposes.