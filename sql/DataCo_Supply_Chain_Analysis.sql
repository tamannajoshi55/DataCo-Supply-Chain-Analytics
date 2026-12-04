
-- DataCo Supply Chain Analytics
-- Individual Assignment: Python and SQL
-- Database: SQLite

PRAGMA foreign_keys = ON;

-- DATABASE TABLE SCHEMA


CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    customer_segment TEXT,
    customer_city TEXT,
    customer_country TEXT,
    customer_state TEXT
);

CREATE TABLE products (
    product_id INTEGER PRIMARY KEY,
    product_name TEXT,
    category_name TEXT,
    product_price REAL,
    product_status INTEGER
);

CREATE TABLE orders (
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
    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);

CREATE TABLE order_items (
    order_item_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    product_id INTEGER,
    sales REAL,
    quantity INTEGER,
    discount_amount REAL,
    discount_rate REAL,
    profit_per_order REAL,
    profit_ratio REAL,
    benefit_per_order REAL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);




-- ==========================================
-- QUERY 1
-- ==========================================

SELECT
    o.order_id,
    oi.order_item_id,
    oi.sales,
    o.order_region,
    p.category_name,
    o.shipping_mode,
    o.delivery_status
FROM order_items oi
INNER JOIN orders o
    ON oi.order_id = o.order_id
LEFT JOIN products p
    ON oi.product_id = p.product_id
ORDER BY oi.sales DESC
LIMIT 10;


-- ==========================================
-- QUERY 2
-- ==========================================

SELECT
    o.order_id,
    oi.sales,
    o.order_region,
    o.shipping_mode,
    o.delivery_status
FROM orders o
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE oi.sales BETWEEN 500 AND 2000
AND o.shipping_mode IN ('First Class', 'Standard Class')
AND (
    o.delivery_status LIKE '%Late%'
    OR o.order_region LIKE 'North%'
)
ORDER BY oi.sales DESC;


-- ==========================================
-- QUERY 3
-- ==========================================

SELECT
    COUNT(*) AS total_customers,
    SUM(
        CASE WHEN customer_state IS NULL
        THEN 1 ELSE 0 END
    ) AS missing_state_records,
    COALESCE(
        GROUP_CONCAT(
            CASE WHEN customer_state IS NULL
            THEN customer_id END
        ),
        'No missing customer IDs'
    ) AS example_missing_customer_ids
FROM customers
WHERE customer_state IS NULL
   OR customer_state IS NOT NULL;


-- ==========================================
-- QUERY 4
-- ==========================================

SELECT
    o.shipping_mode,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(AVG(oi.sales), 2) AS average_sales,
    ROUND(AVG(o.actual_shipping_days), 2)
        AS average_shipping_days,

    CASE
        WHEN AVG(o.actual_shipping_days) <= 2
            THEN 'Fast Delivery'
        WHEN AVG(o.actual_shipping_days) <= 4
            THEN 'Moderate Delivery'
        ELSE 'Slow Delivery'
    END AS delivery_performance

FROM orders o

INNER JOIN order_items oi
    ON o.order_id = oi.order_id

GROUP BY o.shipping_mode
ORDER BY average_shipping_days ASC;


-- ==========================================
-- QUERY 5
-- ==========================================

SELECT
    p.category_name,
    COUNT(oi.order_item_id) AS total_transactions,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(AVG(oi.sales), 2) AS average_sales,
    ROUND(MIN(oi.sales), 2) AS minimum_sales,
    ROUND(MAX(oi.sales), 2) AS maximum_sales
FROM order_items oi
INNER JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.category_name
ORDER BY total_sales DESC;


-- ==========================================
-- QUERY 6
-- ==========================================

SELECT
    p.category_name,
    COUNT(oi.order_item_id) AS total_transactions,
    ROUND(SUM(oi.sales), 2) AS total_sales
FROM order_items oi
INNER JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.category_name
HAVING SUM(oi.sales) > (
    SELECT AVG(category_sales)
    FROM (
        SELECT SUM(oi2.sales) AS category_sales
        FROM order_items oi2
        INNER JOIN products p2
            ON oi2.product_id = p2.product_id
        GROUP BY p2.category_name
    )
)
ORDER BY total_sales DESC;


-- ==========================================
-- QUERY 7
-- ==========================================

SELECT
    o.order_id,
    c.customer_city,
    c.customer_segment,
    p.category_name,
    o.shipping_mode,
    oi.sales,
    o.delivery_status
FROM orders o

INNER JOIN customers c
    ON o.customer_id = c.customer_id

INNER JOIN order_items oi
    ON o.order_id = oi.order_id

INNER JOIN products p
    ON oi.product_id = p.product_id

ORDER BY oi.sales DESC
LIMIT 20;


-- ==========================================
-- QUERY 8
-- ==========================================

SELECT
    c.customer_id,
    c.customer_city,
    c.customer_segment,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(COALESCE(SUM(oi.sales), 0), 2) AS total_sales

FROM customers c

LEFT JOIN orders o
    ON c.customer_id = o.customer_id

LEFT JOIN order_items oi
    ON o.order_id = oi.order_id

GROUP BY
    c.customer_id,
    c.customer_city,
    c.customer_segment

ORDER BY total_orders ASC
LIMIT 20;


-- ==========================================
-- QUERY 9
-- ==========================================

SELECT
    order_region,
    COUNT(*) AS total_orders,

    SUM(
        CASE WHEN delivery_status = 'Late delivery'
        THEN 1 ELSE 0 END
    ) AS late_orders,

    ROUND(
        100.0 * SUM(
            CASE WHEN delivery_status = 'Late delivery'
            THEN 1 ELSE 0 END
        ) / COUNT(*), 2
    ) AS late_delivery_percentage,

    ROUND(AVG(actual_shipping_days), 2)
        AS average_shipping_days

FROM orders

GROUP BY order_region
ORDER BY late_delivery_percentage DESC;


-- ==========================================
-- QUERY 10
-- ==========================================

SELECT
    p.category_name,

    COUNT(oi.order_item_id) AS total_transactions,

    ROUND(AVG(oi.discount_rate), 4)
        AS average_discount_rate,

    ROUND(SUM(oi.sales), 2)
        AS total_sales,

    ROUND(AVG(oi.profit_per_order), 2)
        AS average_profit,

    ROUND(AVG(oi.profit_ratio), 4)
        AS average_profit_ratio,

    CASE
        WHEN AVG(oi.profit_per_order) > 0
            THEN 'Positive Average Profit'
        WHEN AVG(oi.profit_per_order) < 0
            THEN 'Negative Average Profit'
        ELSE 'Zero Average Profit'
    END AS profitability_status

FROM order_items oi

INNER JOIN products p
    ON oi.product_id = p.product_id

GROUP BY p.category_name
ORDER BY total_sales DESC;


-- ==========================================
-- QUERY 11
-- ==========================================

SELECT
    strftime('%Y-%m', o.order_date) AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(AVG(oi.sales), 2) AS average_sales,
    ROUND(AVG(o.actual_shipping_days), 2)
        AS average_shipping_days

FROM orders o

INNER JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_date IS NOT NULL

GROUP BY strftime('%Y-%m', o.order_date)

ORDER BY sales_month;


-- ==========================================
-- QUERY 12
-- ==========================================

SELECT
    c.customer_segment,
    p.category_name,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(oi.order_item_id) AS total_transactions,
    ROUND(SUM(oi.sales), 2) AS total_sales,
    ROUND(AVG(oi.sales), 2) AS average_sales

FROM customers c

INNER JOIN orders o
    ON c.customer_id = o.customer_id

INNER JOIN order_items oi
    ON o.order_id = oi.order_id

INNER JOIN products p
    ON oi.product_id = p.product_id

GROUP BY
    c.customer_segment,
    p.category_name

ORDER BY total_sales DESC;

