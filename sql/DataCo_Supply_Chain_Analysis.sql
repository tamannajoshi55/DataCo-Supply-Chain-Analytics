
-- DataCo Supply Chain Analytics
-- Individual Python and SQL Assignment
-- Database: SQLite

PRAGMA foreign_keys = ON;

-- TABLE STRUCTURE






CREATE TABLE IF NOT EXISTS customers (
    customer_id INTEGER PRIMARY KEY,
    customer_segment TEXT,
    customer_city TEXT,
    customer_country TEXT,
    customer_state TEXT
);

CREATE TABLE IF NOT EXISTS products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT,
    category_name TEXT,
    product_price REAL CHECK (product_price IS NULL OR product_price > 0),
    product_status INTEGER
);

CREATE TABLE IF NOT EXISTS orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    order_date TEXT,
    order_city TEXT,
    order_country TEXT,
    order_region TEXT,
    market TEXT,
    shipping_mode TEXT,
    delivery_status TEXT,
    order_status TEXT,
    actual_shipping_days REAL,
    scheduled_shipping_days REAL,
    late_delivery_risk INTEGER,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER,
    sales REAL,
    quantity INTEGER CHECK (quantity IS NULL OR quantity > 0),
    discount_amount REAL,
    discount_rate REAL,
    profit_per_order REAL,
    profit_ratio REAL,
    benefit_per_order REAL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);


-- QUERY 1: Top 10 highest sales transactions

SELECT
    oi.order_item_id,
    oi.sales,
    o.order_region,
    p.category_name,
    o.shipping_mode
FROM order_items AS oi
INNER JOIN orders AS o ON oi.order_id = o.order_id
INNER JOIN products AS p ON oi.product_id = p.product_id
ORDER BY oi.sales DESC
LIMIT 10;
;


-- QUERY 2: Filter sales using WHERE operators

SELECT
    oi.order_item_id,
    oi.sales,
    o.order_region,
    o.shipping_mode,
    p.category_name
FROM order_items AS oi
INNER JOIN orders AS o ON oi.order_id = o.order_id
INNER JOIN products AS p ON oi.product_id = p.product_id
WHERE oi.sales BETWEEN 100 AND 500
  AND o.shipping_mode IN ('First Class', 'Standard Class')
  AND (
      o.order_region LIKE '%Asia%'
      OR o.order_region LIKE '%Europe%'
  )
ORDER BY oi.sales DESC
LIMIT 25;
;


-- QUERY 3: Missing values using IS NULL and COALESCE

SELECT
    customer_id,
    COALESCE(customer_city, 'Unknown city') AS customer_city,
    COALESCE(customer_country, 'Unknown country') AS customer_country,
    COALESCE(customer_state, 'Unknown state') AS customer_state
FROM customers
WHERE customer_city IS NULL
   OR customer_country IS NULL
   OR customer_state IS NULL
LIMIT 25;
;


-- QUERY 4: SQL functions and CASE WHEN

SELECT
    strftime('%Y-%m', o.order_date) AS order_month,
    CASE
        WHEN oi.sales < 100 THEN 'Below 100'
        WHEN oi.sales < 300 THEN '100 to 299.99'
        ELSE '300 and above'
    END AS sales_band,
    UPPER(o.market) AS market_name_upper,
    COUNT(*) AS transaction_count,
    ROUND(AVG(oi.sales), 2) AS average_sales
FROM order_items AS oi
INNER JOIN orders AS o ON oi.order_id = o.order_id
GROUP BY order_month, sales_band, market_name_upper
ORDER BY order_month, sales_band
LIMIT 30;
;


-- QUERY 5: Sales aggregation

SELECT
    COUNT(*) AS transaction_rows,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(MIN(sales), 2) AS minimum_sales,
    ROUND(MAX(sales), 2) AS maximum_sales
FROM order_items;
;


-- QUERY 6: GROUP BY and HAVING

SELECT
    p.category_name,
    COUNT(*) AS transaction_count,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(AVG(oi.sales), 2) AS average_sales
FROM order_items AS oi
INNER JOIN products AS p ON oi.product_id = p.product_id
GROUP BY p.category_name
HAVING COUNT(*) >= 100
ORDER BY total_sales DESC;
;


-- QUERY 7: INNER JOIN delivery analysis

SELECT
    o.shipping_mode,
    COUNT(*) AS transaction_count,
    ROUND(AVG(o.actual_shipping_days), 2) AS average_actual_days,
    ROUND(AVG(o.scheduled_shipping_days), 2) AS average_scheduled_days,
    ROUND(AVG(o.late_delivery_risk) * 100, 2) AS late_risk_percent
FROM order_items AS oi
INNER JOIN orders AS o ON oi.order_id = o.order_id
GROUP BY o.shipping_mode
ORDER BY average_actual_days DESC;
;


-- QUERY 8: LEFT JOIN customer analysis

SELECT
    c.customer_id,
    c.customer_segment,
    c.customer_country,
    COUNT(o.order_id) AS number_of_orders
FROM customers AS c
LEFT JOIN orders AS o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_segment, c.customer_country
ORDER BY number_of_orders ASC, c.customer_id
LIMIT 25;
;


-- QUERY 9: Regional delivery delay

SELECT
    o.order_region,
    COUNT(*) AS transaction_count,
    ROUND(AVG(o.actual_shipping_days), 2) AS average_actual_days,
    ROUND(AVG(o.scheduled_shipping_days), 2) AS average_scheduled_days,
    ROUND(AVG(o.actual_shipping_days - o.scheduled_shipping_days), 2) AS average_delay_days,
    ROUND(AVG(o.late_delivery_risk) * 100, 2) AS late_risk_percent
FROM order_items AS oi
INNER JOIN orders AS o ON oi.order_id = o.order_id
GROUP BY o.order_region
ORDER BY average_delay_days DESC
LIMIT 15;
;


-- QUERY 10: Discount and profitability analysis

SELECT
    CASE
        WHEN discount_rate < 0.05 THEN 'Below 5%'
        WHEN discount_rate < 0.10 THEN '5% to below 10%'
        WHEN discount_rate < 0.20 THEN '10% to below 20%'
        WHEN discount_rate < 0.30 THEN '20% to below 30%'
        ELSE '30% and above'
    END AS discount_band,
    COUNT(*) AS transaction_count,
    ROUND(AVG(discount_amount), 2) AS average_discount_amount,
    ROUND(AVG(sales), 2) AS average_sales,
    ROUND(AVG(profit_per_order), 2) AS average_profit
FROM order_items
GROUP BY discount_band
ORDER BY MIN(discount_rate);
;


-- QUERY 11: Monthly sales and delivery summary

SELECT
    strftime('%Y-%m', order_date) AS order_month,
    COUNT(*) AS order_item_rows,
    COUNT(DISTINCT o.order_id) AS distinct_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(AVG(actual_shipping_days), 2) AS average_actual_shipping_days
FROM order_items AS oi
INNER JOIN orders AS o ON oi.order_id = o.order_id
GROUP BY order_month
ORDER BY order_month;
;


-- QUERY 12: Customer segment and product analysis

SELECT
    c.customer_segment,
    p.category_name,
    COUNT(*) AS transaction_count,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(AVG(oi.profit_per_order), 2) AS average_profit
FROM order_items AS oi
INNER JOIN orders AS o ON oi.order_id = o.order_id
INNER JOIN customers AS c ON o.customer_id = c.customer_id
INNER JOIN products AS p ON oi.product_id = p.product_id
GROUP BY c.customer_segment, p.category_name
ORDER BY total_sales DESC
LIMIT 20;
;

