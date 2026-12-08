
-- Display the total number of orders
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM orders;

-- Count customer records and unique customers
SELECT
    COUNT(*) AS total_customer_records,
    COUNT(DISTINCT customer_unique_id) AS unique_customers
FROM customers;

-- Count orders according to their status
SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;

-- Calculate total product sales in BRL
SELECT
    ROUND(SUM(price), 2) AS total_product_sales
FROM order_items;

-- Calculate total shipping charges
SELECT
    ROUND(SUM(freight_value), 2) AS total_freight
FROM order_items;

-- Find the top 10 categories by product sales
SELECT
    COALESCE(
        c.product_category_name_english,
        p.product_category_name,
        'Unknown'
    ) AS category,
    ROUND(SUM(oi.price), 2) AS total_sales
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
LEFT JOIN category_translation c
    ON p.product_category_name = c.product_category_name
GROUP BY 1
ORDER BY total_sales DESC
LIMIT 10;

-- Calculate total orders for each month
SELECT
    TO_CHAR(order_purchase_timestamp, 'YYYY-MM')
        AS order_month,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY 1
ORDER BY order_month;

-- Find the most frequently used payment method
SELECT
    payment_type,
    COUNT(*) AS payment_count
FROM order_payments
GROUP BY payment_type
ORDER BY payment_count DESC
LIMIT 1;

-- Calculate total payment value by payment method
SELECT
    payment_type,
    ROUND(SUM(payment_value), 2) AS total_payment
FROM order_payments
GROUP BY payment_type
ORDER BY total_payment DESC;

-- Calculate average review score by category
WITH order_categories AS (
    SELECT DISTINCT
        oi.order_id,
        COALESCE(
            c.product_category_name_english,
            p.product_category_name,
            'Unknown'
        ) AS category
    FROM order_items oi
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation c
        ON p.product_category_name = c.product_category_name
)
SELECT
    oc.category,
    ROUND(AVG(r.review_score), 2) AS average_review
FROM order_categories oc
JOIN order_reviews r
    ON oc.order_id = r.order_id
GROUP BY oc.category
ORDER BY average_review DESC;

-- Find customers who placed more than one order
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
GROUP BY c.customer_unique_id
HAVING COUNT(DISTINCT o.order_id) > 1
ORDER BY total_orders DESC;

-- Calculate average delivery time in calendar days
SELECT
    ROUND(
        AVG(
            order_delivered_customer_date::date
            - order_purchase_timestamp::date
        ), 2
    ) AS average_delivery_days
FROM orders
WHERE order_status = 'delivered'
AND order_delivered_customer_date IS NOT NULL;

-- Count orders delivered after the estimated date
SELECT
    COUNT(*) AS late_delivered_orders
FROM orders
WHERE order_delivered_customer_date IS NOT NULL
AND order_estimated_delivery_date IS NOT NULL
AND order_delivered_customer_date
    > order_estimated_delivery_date;

-- Find the top 10 sellers by product sales
SELECT
    s.seller_id,
    s.seller_city,
    s.seller_state,
    ROUND(SUM(oi.price), 2) AS total_sales
FROM sellers s
JOIN order_items oi
    ON s.seller_id = oi.seller_id
GROUP BY
    s.seller_id,
    s.seller_city,
    s.seller_state
ORDER BY total_sales DESC
LIMIT 10;	