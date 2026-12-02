#!/bin/sh
# Downloads the Olist Brazilian E-Commerce Public Dataset (CC BY-NC-SA 4.0), 7 gzipped CSVs (~29 MB), into data/
set -e
cd "$(dirname "$0")" && mkdir -p data
for f in olist_orders_dataset olist_order_items_dataset olist_order_payments_dataset olist_customers_dataset \
         olist_order_reviews_dataset olist_products_dataset product_category_name_translation; do
  curl -sSfL -o "data/$f.csv.gz" "https://raw.githubusercontent.com/infobarbosa/dataset-olist/main/data/$f.csv.gz"
  echo "Saved data/$f.csv.gz"
done
