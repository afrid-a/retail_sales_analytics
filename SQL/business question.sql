-- Q1--Management wants to know whether customers return to purchase again.

-- Your task:
-- - Count customers with at least two delivered orders.
-- - Calculate the repeat-customer percentage.
-- - Calculate the average number of days between the first and second purchases.
-- Skills: ROW_NUMBER(), date arithmetic, conditional aggregation

WITH delivered AS (
    SELECT customer_id,
           order_id,
           order_date,
           ROW_NUMBER() OVER 
		   (PARTITION BY customer_id
                            ORDER BY order_date, order_id) AS rn
    FROM orders
    WHERE order_status = 'Delivered'
),
customer_summary AS (
    SELECT customer_id,
           MAX(rn) AS delivered_orders,
           MIN(CASE WHEN rn = 1 THEN order_date END) AS first_order,
           MIN(CASE WHEN rn = 2 THEN order_date END) AS second_order
    FROM delivered
    GROUP BY customer_id
)
SELECT COUNT(*) AS customers_with_delivered_orders,
       COUNT(CASE WHEN delivered_orders >= 2 THEN 1 END) AS repeat_customers,
       ROUND(100.0 * COUNT(CASE WHEN delivered_orders >= 2 THEN 1 END)
             / COUNT(*), 2) AS repeat_pct,
       ROUND(AVG(second_order - first_order), 1) AS avg_days_first_to_second
FROM customer_summary;
--------------------------------------------------------------------------------------------------
--Q2 Customer segmentation
-- The marketing team wants to
-- divide customers into useful groups.
-- Your task:
-- Identify high-value, regular, occasional, lapsed and never-purchased customers.
-- Use spending, purchase frequency and recency.
-- Explain what campaign you would recommend for each segment.
-- Skills: CASE, CTEs, LEFT JOIN, aggregates

WITH customer_stats AS (
    SELECT c.customer_id,
           c.customer_name,
           COUNT(DISTINCT o.order_id) AS orders,
           COALESCE(SUM(oi.quantity * oi.unit_price
                        * (1 - COALESCE(oi.discount_pct, 0) / 100.0)), 0) AS total_spent,
           MAX(o.order_date) AS last_order_date
    FROM customers c
    LEFT JOIN orders o
      ON o.customer_id = c.customer_id
     AND o.order_status = 'Delivered'
    LEFT JOIN order_items oi
      ON oi.order_id = o.order_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT customer_name,
       orders,
       ROUND(total_spent, 2)           AS total_spent,
       last_order_date,
       CASE
           WHEN orders = 0                               THEN 'Never purchased'
           WHEN CURRENT_DATE - last_order_date > 180      THEN 'Lapsed'
           WHEN total_spent >= 10000                      THEN 'High-value'
           WHEN orders >= 2                              THEN 'Regular'
           ELSE 'Occasional'
       END AS segment
FROM customer_stats
ORDER BY total_spent DESC;
-------------------------------------------------------------------------------------------------------
-- Q3. Customer lifetime value proxy
-- The company wants to identify customers who have generated the most value over their purchasing history.

-- Your task:
-- - Calculate each customer's total historical revenue.
-- - Calculate their number of delivered orders and average order value.
-- - Rank customers by historical revenue.
-- - Explain why historical spending is not the same as predicted future lifetime value.
-- Skills: COUNT, SUM, AVG, grouping and ranking

WITH order_totals AS (
    SELECT o.order_id,
           o.customer_id,
           SUM(oi.quantity * oi.unit_price
               * (1 - COALESCE(oi.discount_pct, 0) / 100.0)) AS order_revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY o.order_id, o.customer_id
),
customer_value AS (
    SELECT c.customer_id,
           c.customer_name,
           COUNT(ot.order_id)       AS delivered_orders,
           SUM(ot.order_revenue)    AS total_revenue,
           AVG(ot.order_revenue)    AS avg_order_value
    FROM customers c
    JOIN order_totals ot ON ot.customer_id = c.customer_id
    GROUP BY c.customer_id, c.customer_name
)
SELECT customer_name,
       delivered_orders,
       ROUND(total_revenue, 2)    AS total_revenue,
       ROUND(avg_order_value, 2)  AS avg_or  der_value,
       RANK() OVER (ORDER BY total_revenue DESC) AS revenue_rank
FROM customer_value
ORDER BY revenue_rank;
-----------------------------------------------------------------------------------------------------------
-- Q4. Product Return Problems
-- The Operations Manager wants to identify products
-- that customers frequently return.

-- Your task:
-- - Calculate units sold and units returned by product.
-- - Calculate the unit-return rate.
-- - Compare return reasons and refund amounts.
-- - Recommend which products require further investigation.
--
-- Skills: joins, CTEs, conditional aggregation

WITH sold AS (
    SELECT oi.product_id,
           SUM(oi.quantity)                 AS units_sold,
           SUM(oi.quantity * oi.unit_price) AS gross_revenue
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY oi.product_id
),
reason_detail AS (
    SELECT oi.product_id,
           r.return_reason,
           SUM(r.quantity_returned) AS units,
           SUM(r.refund_amount)     AS refund
    FROM returns r
    JOIN order_items oi ON oi.order_item_id = r.order_item_id
    GROUP BY oi.product_id, r.return_reason
),
returned AS (
    SELECT product_id,
           SUM(units)  AS units_returned,
           SUM(refund) AS refund_amount,
           SUM(CASE WHEN return_reason IN ('Damaged product', 'Quality issue', 'Wrong item')
                    THEN units ELSE 0 END) AS fault_units,
           (ARRAY_AGG(return_reason ORDER BY refund DESC))[1] AS top_reason
    FROM reason_detail
    GROUP BY product_id
),
product_stats AS (
    SELECT p.product_name,
           s.units_sold,
           COALESCE(r.units_returned, 0) AS units_returned,
           ROUND(100.0 * COALESCE(r.units_returned, 0) / NULLIF(s.units_sold, 0), 1) AS return_rate_pct,
           COALESCE(r.refund_amount, 0)  AS refund_amount,
           COALESCE(r.fault_units, 0)    AS fault_units,
           r.top_reason
    FROM products p
    JOIN sold s          ON s.product_id = p.product_id
    LEFT JOIN returned r ON r.product_id = p.product_id
),
benchmark AS (
    SELECT 100.0 * SUM(units_returned) / NULLIF(SUM(units_sold), 0) AS company_rate
    FROM product_stats
)
SELECT ps.product_name,
       ps.units_sold,
       ps.units_returned,
       ps.return_rate_pct,
       ps.refund_amount,
       ROUND(100.0 * ps.refund_amount
             / NULLIF(SUM(ps.refund_amount) OVER (), 0), 1) AS pct_of_total_refunds,
       ps.top_reason,
       CASE
           WHEN ps.return_rate_pct >= 1.5 * b.company_rate AND ps.fault_units > 0
                THEN 'Investigate: quality / fulfilment'
           WHEN ps.return_rate_pct >= 1.5 * b.company_rate
                THEN 'Watch'
           ELSE 'OK'
       END AS recommendation
FROM product_stats ps
CROSS JOIN benchmark b
ORDER BY ps.return_rate_pct DESC NULLS LAST;
---------------------------------------------------------------------------------------------------------

-- Q5. Product performance within categories
-- Management wants to identify the top three
-- products in each category.

-- Your task:
-- - Rank products by revenue within each category.
-- - Return the top three products per category.
-- - Explain why ranking products within their categories
--   can be more useful than ranking all products together.
--
-- Skills: DENSE_RANK(), PARTITION BY, CTEs

WITH product_revenue AS (
    SELECT p.category,
           p.product_id,
           p.product_name,
           SUM(oi.quantity * oi.unit_price
               * (1 - COALESCE(oi.discount_pct, 0) / 100.0)) AS revenue
    FROM products p
    JOIN order_items oi ON oi.product_id = p.product_id
    JOIN orders o       ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY p.category, p.product_id, p.product_name
),
ranked AS (
    SELECT category,
           product_name,
           ROUND(revenue, 2) AS revenue,
           DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS category_rank
    FROM product_revenue
)
SELECT category,
       category_rank,
       product_name,
       revenue
FROM ranked
WHERE category_rank <= 3
ORDER BY category, category_rank;
------------------------------------------------------------------------------------------------------------------
-- Q6. Late deliveries
-- The Logistics Manager wants to know whether deliveries
-- are meeting customer promises.

-- Your task:
-- - Calculate average delivery time by region.
-- - Calculate the percentage of delivered orders
--   that arrived after the promised date.
-- - Identify the regions that need further investigation.
-- Skills: date arithmetic, filtered aggregates, AVG, CASE

WITH delivered AS (
    SELECT c.state                                AS region,
           o.order_id,
           o.deliver_date - o.shipped_date        AS delivery_days,
           o.deliver_date - o.expected_date       AS days_late
    FROM orders o
    JOIN customers c ON c.customer_id = o.customer_id
    WHERE o.order_status = 'Delivered'
      AND o.shipped_date  IS NOT NULL
      AND o.deliver_date  IS NOT NULL
      AND o.expected_date IS NOT NULL
)
SELECT region,
       COUNT(*)                                              AS delivered_orders,
       ROUND(AVG(delivery_days), 1)                          AS avg_delivery_days,
       COUNT(*) FILTER (WHERE days_late > 0)                 AS late_orders,
       ROUND(100.0 * COUNT(*) FILTER (WHERE days_late > 0)
             / NULLIF(COUNT(*), 0), 1)                       AS late_pct
FROM delivered
GROUP BY region
ORDER BY late_pct DESC NULLS LAST;
------------------------------------------------------------------------------------------------------------
-- Q7. Revenue recovery opportunity
-- The Sales Director wants to know which products may benefit from a
-- pricing or promotion review.

-- Your task:
-- - Identify products with high unit sales but low gross margin.
-- - Calculate the difference between list price and the average discounted
--   selling price.
-- - Estimate the revenue difference if those units had sold at list
--   price.
-- - Explain why this estimate does not necessarily mean additional
--   revenue.
--
-- Skills: window functions, conditional aggregation, scenario analysis
SELECT
    p.product_id,
    p.product_name,
    p.category,

    SUM(oi.quantity) AS units_sold,

    ROUND(
        SUM(
            oi.quantity * oi.unit_price *
            (1 - COALESCE(oi.discount_pct, 0) / 100.0)
        ), 2
    ) AS actual_revenue,

    ROUND(
        SUM(
            oi.quantity * (
                oi.unit_price *
                (1 - COALESCE(oi.discount_pct, 0) / 100.0)
                - oi.unit_cost
            )
        ), 2
    ) AS gross_profit,

    ROUND(
        100.0 * SUM(
            oi.quantity * (
                oi.unit_price *
                (1 - COALESCE(oi.discount_pct, 0) / 100.0)
                - oi.unit_cost
            )
        ) / NULLIF(
            SUM(
                oi.quantity * oi.unit_price *
                (1 - COALESCE(oi.discount_pct, 0) / 100.0)
            ), 0
        ), 2
    ) AS gross_margin_pct,

    p.unit_price AS list_price,

    ROUND(
        SUM(
            oi.quantity * oi.unit_price *
            (1 - COALESCE(oi.discount_pct, 0) / 100.0)
        ) / NULLIF(SUM(oi.quantity), 0), 2
    ) AS avg_selling_price,

    ROUND(
        p.unit_price -
        (
            SUM(
                oi.quantity * oi.unit_price *
                (1 - COALESCE(oi.discount_pct, 0) / 100.0)
            ) / NULLIF(SUM(oi.quantity), 0)
        ), 2
    ) AS price_difference,

    ROUND(
        SUM(oi.quantity) * p.unit_price -
        SUM(
            oi.quantity * oi.unit_price *
            (1 - COALESCE(oi.discount_pct, 0) / 100.0)
        ), 2
    ) AS estimated_revenue_gap,

    CASE
        WHEN SUM(oi.quantity) >= 10
             AND
             100.0 * SUM(
                 oi.quantity * (
                     oi.unit_price *
                     (1 - COALESCE(oi.discount_pct, 0) / 100.0)
                     - oi.unit_cost
                 )
             ) / NULLIF(
                 SUM(
                     oi.quantity * oi.unit_price *
                     (1 - COALESCE(oi.discount_pct, 0) / 100.0)
                 ), 0
             ) < 20
        THEN 'High Opportunity'

        ELSE 'Review Later'
    END AS opportunity_status

FROM products p

INNER JOIN order_items oi
    ON p.product_id = oi.product_id

INNER JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'Delivered'

GROUP BY
    p.product_id,
    p.product_name,
    p.category,
    p.unit_price

ORDER BY estimated_revenue_gap DESC;
-------------------------========================================================
-- Q8. Month-end executive report
-- The CEO needs a concise monthly business report.

-- Your task:
-- - Calculate monthly revenue, gross profit, order count and average order value.
-- - Compare performance against the previous month.
-- - Identify the top category and top product.
-- - Provide three recommendations supported by the results.
-- Skills: CTEs, multiple aggregations, window functions and business communication
WITH line_items AS (
    SELECT o.order_id,
           DATE_TRUNC('month', o.order_date)::date AS month,
           oi.quantity * oi.unit_price
               * (1 - COALESCE(oi.discount_pct, 0) / 100.0)        AS revenue,
           oi.quantity * COALESCE(oi.unit_cost, p.unit_cost, 0)    AS cost
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.order_status = 'Delivered'
),
monthly AS (
    SELECT month,
           COUNT(DISTINCT order_id) AS orders,
           SUM(revenue)             AS revenue,
           SUM(revenue - cost)      AS gross_profit
    FROM line_items
    GROUP BY month
),
comparison AS (
    SELECT month,
           orders,
           revenue,
           gross_profit,
           revenue / NULLIF(orders, 0)               AS avg_order_value,
           LAG(revenue)      OVER (ORDER BY month)   AS prev_revenue,
           LAG(gross_profit) OVER (ORDER BY month)   AS prev_profit,
           LAG(orders)       OVER (ORDER BY month)   AS prev_orders
    FROM monthly
)
SELECT month,
       orders,
       ROUND(revenue, 2)         AS revenue,
       ROUND(gross_profit, 2)    AS gross_profit,
       ROUND(100.0 * gross_profit / NULLIF(revenue, 0), 1)                        AS margin_pct,
       ROUND(avg_order_value, 2) AS avg_order_value,
       ROUND(100.0 * (revenue - prev_revenue) / NULLIF(prev_revenue, 0), 1)       AS revenue_mom_pct,
       ROUND(100.0 * (gross_profit - prev_profit) / NULLIF(prev_profit, 0), 1)    AS profit_mom_pct,
       ROUND(100.0 * (orders - prev_orders) / NULLIF(prev_orders, 0), 1)          AS orders_mom_pct
FROM comparison
ORDER BY month DESC;

SELECT p.category AS top_category,
       ROUND(SUM(oi.quantity * oi.unit_price
                 * (1 - COALESCE(oi.discount_pct, 0) / 100.0)), 2) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
JOIN products p     ON p.product_id = oi.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY revenue DESC
LIMIT 1;


WITH product_month AS (
    SELECT p.product_name,
           SUM(oi.quantity * oi.unit_price
               * (1 - COALESCE(oi.discount_pct, 0) / 100.0)) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.order_status = 'Delivered'
    GROUP BY p.product_name
),
ranked AS (
    SELECT product_name, revenue,
           RANK() OVER (ORDER BY revenue DESC) AS rnk
    FROM product_month
)
SELECT  product_name AS top_product, ROUND(revenue, 2) AS revenue
FROM ranked
WHERE rnk = 1
ORDER BY REVENUE
limit 1;
---------------------------------------------------------------------------------------------------------
-- Q9. Which months show declining sales, and how much did revenue change compared with the previous month?
-- Intermediate
-- Skills: DATE_TRUNC, SUM, LAG, window functions.
WITH monthly_sales AS (
    SELECT DATE_TRUNC('month', o.order_date)::date AS month,
           SUM(oi.quantity * oi.unit_price
               * (1 - COALESCE(oi.discount_pct, 0) / 100.0)) AS revenue
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY 1
),
comparison AS (
    SELECT month,
           revenue,
           LAG(revenue) OVER (ORDER BY month) AS previous_revenue
    FROM monthly_sales
)
SELECT month,
       ROUND(revenue, 2)                            AS revenue,
       ROUND(previous_revenue, 2)                   AS previous_revenue,
       ROUND(revenue - previous_revenue, 2)         AS revenue_change,
       ROUND(100.0 * (revenue - previous_revenue)
             / NULLIF(previous_revenue, 0), 1)      AS change_pct
FROM comparison
WHERE revenue < previous_revenue
ORDER BY month;
-------------------------------------------------------------------------
-- Q10. Which product categories contribute the most revenue, 
-- and what percentage of total sales does each category represent?
-- Intermediate
-- Skills: JOIN, GROUP BY, aggregate functions, subqueries.
select p.category , sum(oi.unit_price*oi.quantity) as revenue , 
ROUND(100.0 * (sum(oi.unit_price*oi.quantity)) / NULLIF(sum(sum(oi.unit_price*oi.quantity))over (),0), 2)  as pct
from order_items oi
join products p on oi.product_id=p.product_id
join orders o on oi.order_id=o.order_id
where o.order_status = 'Delivered'
group by 1
order by revenue desc ;
-------------------------------------------------------------------------