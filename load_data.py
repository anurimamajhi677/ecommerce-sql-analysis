"""Load the Olist CSV files (data/*.csv.gz) into a SQLite database: data/olist.db

Usage: python3 load_data.py
"""
import csv, gzip, os, sqlite3

ROOT = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(ROOT, "data")
DB = os.path.join(DATA, "olist.db")

TABLES = {  # table name: source file
    "orders": "olist_orders_dataset",
    "order_items": "olist_order_items_dataset",
    "payments": "olist_order_payments_dataset",
    "customers": "olist_customers_dataset",
    "reviews": "olist_order_reviews_dataset",
    "products": "olist_products_dataset",
    "category_translation": "product_category_name_translation",
}
NUMERIC = {"price", "freight_value", "payment_value", "payment_installments",
           "payment_sequential", "order_item_id", "review_score"}

if os.path.exists(DB):
    os.remove(DB)
con = sqlite3.connect(DB)
for table, name in TABLES.items():
    with gzip.open(os.path.join(DATA, name + ".csv.gz"), "rt", encoding="utf-8-sig", newline="") as f:
        reader = csv.reader(f)
        cols = next(reader)
        types = ["REAL" if c in NUMERIC else "TEXT" for c in cols]
        con.execute(f"CREATE TABLE {table} ({', '.join(f'{c} {t}' for c, t in zip(cols, types))})")
        rows = [[(None if v == "" else v) for v in r] for r in reader]
        con.executemany(f"INSERT INTO {table} VALUES ({','.join('?' * len(cols))})", rows)
        print(f"{table}: {len(rows):,} rows")
con.execute("CREATE INDEX ix_items_order ON order_items(order_id)")
con.execute("CREATE INDEX ix_pay_order ON payments(order_id)")
con.execute("CREATE INDEX ix_rev_order ON reviews(order_id)")
con.execute("CREATE INDEX ix_orders_cust ON orders(customer_id)")
con.execute("CREATE INDEX ix_cust_id ON customers(customer_id)")
con.commit()
print("->", DB)
