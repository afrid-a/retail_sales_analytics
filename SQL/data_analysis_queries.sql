CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(50),
    state VARCHAR(50)
);

CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    unit_price NUMERIC(10, 2)
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id),
    order_date DATE
);

CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT REFERENCES orders(order_id),
    product_id INT REFERENCES products(product_id),
    quantity INT,
    unit_price NUMERIC(10, 2)
);

ALTER TABLE customers
ADD COLUMN signup_date DATE;
UPDATE customers
SET signup_date = CASE
    WHEN customer_id = 1 THEN DATE '2025-01-10'
    WHEN customer_id = 2 THEN DATE '2025-01-15'
    WHEN customer_id = 3 THEN DATE '2025-02-05'
    WHEN customer_id = 4 THEN DATE '2025-02-18'
    WHEN customer_id = 5 THEN DATE '2025-03-10'
    WHEN customer_id = 6 THEN DATE '2025-03-20'
    WHEN customer_id = 7 THEN DATE '2025-04-05'
    WHEN customer_id = 8 THEN DATE '2025-04-15'
    WHEN customer_id = 9 THEN DATE '2025-05-01'
    WHEN customer_id = 10 THEN DATE '2025-05-15'
END
WHERE customer_id BETWEEN 1 AND 10;

alter table orders
add column order_status varchar(50),
add column sales_channel varchar(50),
add column payment_method varchar(50),
add column promised_delivery_date date,
add column shipped_date date;
alter table orders
add column delivered_date date;

UPDATE orders
SET
    order_status = CASE
        WHEN order_id IN (1006, 1012) THEN 'Cancelled'
        WHEN order_id = 1018 THEN 'Shipped'
        WHEN order_id = 1020 THEN 'Processing'
        ELSE 'Delivered'
    END,

    sales_channel = CASE
        WHEN order_id % 3 = 0 THEN 'Store'
        WHEN order_id % 3 = 1 THEN 'Online'
        ELSE 'Mobile App'
    END,

    payment_method = CASE
        WHEN order_id % 4 = 0 THEN 'UPI'
        WHEN order_id % 4 = 1 THEN 'Credit Card'
        WHEN order_id % 4 = 2 THEN 'Debit Card'
        ELSE 'Cash'
    END,

    promised_delivery_date = order_date + 4,

    shipped_date = CASE
        WHEN order_id NOT IN (1006, 1012, 1020)
            THEN order_date + 1
        ELSE NULL
    END,

    delivered_date = CASE
        WHEN order_id IN (1006, 1012, 1018, 1020)
            THEN NULL
        WHEN order_id % 4 = 0
            THEN order_date + 6
        ELSE order_date + 3
    END;

	alter table products
	add column unit_cost  DECIMAL(10, 2);
	UPDATE products
SET unit_cost = CASE product_id
    WHEN 101 THEN 42000
    WHEN 102 THEN 500
    WHEN 103 THEN 900
    WHEN 104 THEN 5200
    WHEN 105 THEN 4500
    WHEN 106 THEN 140
    WHEN 107 THEN 60
    WHEN 108 THEN 250
    WHEN 109 THEN 1100
    WHEN 110 THEN 9000
END
WHERE product_id BETWEEN 101 AND 110;


--1. Monthly revenue analysis
SELECT
    DATE_TRUNC('month', o.order_date)::DATE AS sales_month,
    SUM(oi.quantity * oi.unit_price) AS monthly_revenue
FROM orders o
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY DATE_TRUNC('month', o.order_date)
ORDER BY sales_month;

--2. Category-wise sales analysis
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;

--3. Product performance analysis
SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS units_sold,
    SUM(oi.quantity * oi.unit_price) AS total_revenue,
    AVG(oi.unit_price) AS average_selling_price
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC;

--4. Customer revenue analysis
SELECT
    c.customer_id,
    c.customer_name,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

--5. Top-selling products
SELECT
    p.product_id,
    p.product_name,
    SUM(oi.quantity) AS total_units_sold
FROM products p
INNER JOIN order_items oi
    ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_units_sold DESC
LIMIT 5;

--6. Top customers
SELECT
    c.customer_id,
    c.customer_name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_revenue DESC
LIMIT 5;

-- 7. Sales trends
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', o.order_date)::DATE AS sales_month,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    INNER JOIN order_items oi
        ON o.order_id = oi.order_id
    GROUP BY DATE_TRUNC('month', o.order_date)
),
sales_comparison AS (
    SELECT
        sales_month,
        revenue,
        LAG(revenue) OVER (
            ORDER BY sales_month
        ) AS previous_revenue
    FROM monthly_sales
)
SELECT
    sales_month,
    ROUND(revenue, 2) AS revenue,
    ROUND(previous_revenue, 2) AS previous_revenue,
    ROUND(revenue - previous_revenue, 2) AS revenue_change,
    ROUND(
        100.0 * (revenue - previous_revenue)
        / NULLIF(previous_revenue, 0),
        2
    ) AS growth_percentage
FROM sales_comparison
ORDER BY sales_month;

--8. Aggregations using SUM(), COUNT(), and AVG()
SELECT
    SUM(quantity * unit_price) AS total_revenue,
    SUM(quantity) AS total_units_sold,
    COUNT(*) AS total_order_items,
    AVG(unit_price) AS average_unit_price
FROM order_items;

--9. Joins between tables
SELECT
    c.customer_name,
    o.order_id,
    o.order_date,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price AS revenue
FROM customers c
INNER JOIN orders o
    ON c.customer_id = o.customer_id
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
INNER JOIN products p
    ON oi.product_id = p.product_id
ORDER BY o.order_date;


--10. CTEs (WITH)
WITH category_sales AS (
    SELECT
        p.category,
        SUM(oi.quantity * oi.unit_price) AS total_revenue
    FROM products p
    INNER JOIN order_items oi
        ON p.product_id = oi.product_id
    GROUP BY p.category
)
SELECT
    category,
    total_revenue,
    DENSE_RANK() OVER (
        ORDER BY total_revenue DESC
    ) AS category_rank
FROM category_sales
ORDER BY category_rank;