# Data

## Dataset
Brazilian E-Commerce Public Dataset by Olist (Kaggle)
Link: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

About 100k orders placed between 2016 and 2018 on the Olist store,
a Brazilian online marketplace. It covers orders, customers, products,
sellers, payments, reviews, and locations.

## Files (9 CSV tables)
| File | Description |
|---|---|
| olist_orders_dataset.csv | Order status and purchase, delivery, and estimated dates |
| olist_order_items_dataset.csv | Items in each order: product, seller, price, freight |
| olist_customers_dataset.csv | Customer ID, unique ID, city, state, zip prefix |
| olist_products_dataset.csv | Product category, size, weight, photos |
| olist_sellers_dataset.csv | Seller ID, city, state, zip prefix |
| olist_order_payments_dataset.csv | Payment type, installments, payment value |
| olist_order_reviews_dataset.csv | Review score and comments |
| olist_geolocation_dataset.csv | Zip prefix with latitude and longitude |
| product_category_name_translation.csv | Category names in Portuguese and English |

## How to get the data
1. Sign in to Kaggle (free account) and open the link above.
2. Click Download and unzip the file.
3. Place all 9 CSV files in this folder: data/olist/

## Notes
- The raw CSV files are NOT uploaded to GitHub (blocked by .gitignore).
- Cleaned and merged files created by the notebooks (olist_master.csv,
  rfm_segments.csv, and the data/powerbi folder) are also not uploaded.
- Data credit: Olist, published on Kaggle. Check the license on the Kaggle page.