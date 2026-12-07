
SELECT table_name

FROM information_schema.tables

WHERE table_schema = 'public'

ORDER BY table_name;

SELECT 'orders' AS table_name, COUNT(*) AS total_rows
FROM orders

UNION ALL

SELECT 'order_items', COUNT(*)
FROM order_items

UNION ALL

SELECT 'customers', COUNT(*)
FROM customers

UNION ALL

SELECT 'products', COUNT(*)
FROM products

UNION ALL

SELECT 'sellers', COUNT(*)
FROM sellers

UNION ALL

SELECT 'payments', COUNT(*)
FROM payments

UNION ALL

SELECT 'reviews', COUNT(*)
FROM reviews

UNION ALL

SELECT 'categories', COUNT(*)
FROM categories;

CREATE INDEX idx_order_items_order_id
ON order_items(order_id);

CREATE INDEX idx_orders_customer_id
ON orders(customer_id);

CREATE INDEX idx_order_items_product_id
ON order_items(product_id);

SELECT
    tablename,
    indexname
FROM pg_indexes
WHERE schemaname = 'public'
ORDER BY tablename, indexname;

SELECT
    SUM(oi.price) AS total_revenue,

    COUNT(DISTINCT o.order_id) AS total_orders,

    COUNT(DISTINCT c.customer_unique_id) AS total_customers,

    ROUND(
        SUM(oi.price)::numeric /
        COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered';

WITH monthly_sales AS (

    SELECT
        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        ) AS month,

        SUM(oi.price) AS revenue

    FROM order_items oi

    JOIN orders o
        ON oi.order_id = o.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY 1
)

SELECT
    month,
    revenue,

    LAG(revenue) OVER (
        ORDER BY month
    ) AS previous_month_revenue,

    ROUND(
        (
            100.0 * (
                revenue -
                LAG(revenue) OVER (ORDER BY month)
            ) /
            NULLIF(
                LAG(revenue) OVER (ORDER BY month),
                0
            )
        )::numeric,
        2
    ) AS mom_growth_percentage

FROM monthly_sales

ORDER BY month;

SELECT

    COALESCE(
        t.product_category_name_english,
        'Unknown'
    ) AS category,

    ROUND(
        SUM(oi.price)::numeric,
        2
    ) AS total_revenue

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN products p
    ON oi.product_id = p.product_id

LEFT JOIN categories t
    ON p.product_category_name =
       t.product_category_name

WHERE o.order_status = 'delivered'

GROUP BY 1

ORDER BY total_revenue DESC

LIMIT 10;



SELECT

    c.customer_state,

    ROUND(
        SUM(oi.price)::numeric,
        2
    ) AS total_revenue,

    COUNT(DISTINCT o.order_id) AS total_orders

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

JOIN customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_state

ORDER BY total_revenue DESC;

WITH category_state_revenue AS (

    SELECT
        c.customer_state,

        COALESCE(
            t.product_category_name_english,
            'Unknown'
        ) AS category,

        ROUND(
            SUM(oi.price)::numeric,
            2
        ) AS revenue

    FROM order_items oi

    JOIN orders o
        ON oi.order_id = o.order_id

    JOIN customers c
        ON o.customer_id = c.customer_id

    JOIN products p
        ON oi.product_id = p.product_id

    LEFT JOIN categories t
        ON p.product_category_name =
           t.product_category_name

    WHERE o.order_status = 'delivered'

    GROUP BY 1, 2

),

ranked_categories AS (

    SELECT
        customer_state,
        category,
        revenue,

        RANK() OVER (
            PARTITION BY customer_state
            ORDER BY revenue DESC
        ) AS category_rank

    FROM category_state_revenue

)

SELECT *

FROM ranked_categories

WHERE category_rank <= 5

ORDER BY customer_state, category_rank;

SELECT

    oi.seller_id,

    ROUND(
        SUM(oi.price)::numeric,
        2
    ) AS total_revenue,

    COUNT(DISTINCT oi.order_id) AS total_orders

FROM order_items oi

JOIN orders o
    ON oi.order_id = o.order_id

WHERE o.order_status = 'delivered'

GROUP BY oi.seller_id

ORDER BY total_revenue DESC

LIMIT 10;

SELECT

    c.customer_state,

    -- Average delivery time in days
    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    o.order_delivered_customer_date -
                    o.order_purchase_timestamp
                )
            ) / 86400
        )::numeric,
        2
    ) AS avg_delivery_days,

    -- Percentage of late deliveries
    ROUND(
        (
            100.0 * AVG(
                CASE
                    WHEN o.order_delivered_customer_date >
                         o.order_estimated_delivery_date
                    THEN 1
                    ELSE 0
                END
            )
        )::numeric,
        2
    ) AS late_percentage,

    -- Total delivered orders
SELECT

    c.customer_state,

    -- Average delivery time in days
    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    o.order_delivered_customer_date -
                    o.order_purchase_timestamp
                )
            ) / 86400
        )::numeric,
        2
    ) AS avg_delivery_days,

    -- Late delivery percentage
    ROUND(
        (
            100.0 * AVG(
                CASE
                    WHEN o.order_delivered_customer_date >
                         o.order_estimated_delivery_date
                    THEN 1
                    ELSE 0
                END
            )
        )::numeric,
        2
    ) AS late_percentage,

    -- Total delivered orders
 SELECT
    c.customer_state,

    ROUND(
        AVG(
            EXTRACT(
                EPOCH FROM (
                    o.order_delivered_customer_date -
                    o.order_purchase_timestamp
                )
            ) / 86400
        )::numeric,
        2
    ) AS avg_delivery_days,

    ROUND(
        (
            COUNT(
                CASE
                    WHEN o.order_delivered_customer_date >
                         o.order_estimated_delivery_date
                    THEN 1
                END
            ) * 100.0
            / COUNT(*)
        )::numeric,
        2
    ) AS late_percentage,

    COUNT(DISTINCT o.order_id) AS total_orders

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
    AND o.order_purchase_timestamp IS NOT NULL
    AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY c.customer_state

ORDER BY avg_delivery_days DESC;

SELECT

    CASE
        WHEN o.order_delivered_customer_date >
             o.order_estimated_delivery_date
        THEN 'Late'
        ELSE 'On-Time or Early'
    END AS delivery_status,

    ROUND(
        AVG(r.review_score)::numeric,
        2
    ) AS average_review_score,

    COUNT(DISTINCT o.order_id) AS total_orders

FROM orders o

JOIN reviews r
    ON o.order_id = r.order_id

WHERE o.order_status = 'delivered'

    AND o.order_delivered_customer_date IS NOT NULL

    AND o.order_estimated_delivery_date IS NOT NULL

    AND r.review_score IS NOT NULL

GROUP BY 1

ORDER BY 1;

SELECT

    payment_type,

    COUNT(*) AS total_transactions,

    ROUND(
        (
            100.0 * COUNT(*) /
            SUM(COUNT(*)) OVER ()
        )::numeric,
        2
    ) AS payment_percentage

FROM payments

GROUP BY payment_type

ORDER BY total_transactions DESC;

WITH customer_orders AS (

    SELECT

        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders

    FROM orders o

    JOIN customers c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id

)

SELECT

    CASE

        WHEN total_orders = 1
            THEN 'One-Time Customer'

        ELSE 'Repeat Customer'

    END AS customer_type,

    COUNT(*) AS total_customers,

    ROUND(
        (
            100.0 * COUNT(*) /
            SUM(COUNT(*)) OVER ()
        )::numeric,
        2
    ) AS customer_percentage

FROM customer_orders

GROUP BY 1

ORDER BY total_customers DESC;

WITH customer_orders AS (

    SELECT
        c.customer_unique_id,

        COUNT(DISTINCT o.order_id) AS total_orders

    FROM orders o

    JOIN customers c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id

)

SELECT

    COUNT(*) AS total_customers,

    COUNT(*) FILTER (
        WHERE total_orders > 1
    ) AS repeat_customers,

    ROUND(
        (
            100.0 *
            COUNT(*) FILTER (
                WHERE total_orders > 1
            ) / COUNT(*)
        )::numeric,
        2
    ) AS repeat_customer_percentage

FROM customer_orders;

WITH monthly_revenue AS (

    SELECT

        DATE_TRUNC(
            'month',
            o.order_purchase_timestamp
        ) AS month,

        ROUND(
            SUM(oi.price)::numeric,
            2
        ) AS revenue

    FROM order_items oi

    JOIN orders o
        ON oi.order_id = o.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY 1

)

SELECT

    month,

    revenue,

    ROUND(
        SUM(revenue) OVER (
            ORDER BY month
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        )::numeric,
        2
    ) AS cumulative_revenue

FROM monthly_revenue

ORDER BY month;

WITH customer_first_purchase AS (

    SELECT

        c.customer_unique_id,

        MIN(o.order_purchase_timestamp) AS first_order

    FROM orders o

    JOIN customers c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id

)

SELECT

    DATE_TRUNC(
        'month',
        first_order
    ) AS cohort_month,

    COUNT(*) AS new_customers

FROM customer_first_purchase

GROUP BY 1

ORDER BY 1;

WITH customer_lifetime_value AS (

    SELECT

        c.customer_unique_id,

        ROUND(
            SUM(oi.price)::numeric,
            2
        ) AS lifetime_revenue

    FROM order_items oi

    JOIN orders o
        ON oi.order_id = o.order_id

    JOIN customers c
        ON o.customer_id = c.customer_id

    WHERE o.order_status = 'delivered'

    GROUP BY c.customer_unique_id

)

SELECT

    customer_unique_id,

    lifetime_revenue,

    NTILE(10) OVER (
        ORDER BY lifetime_revenue DESC
    ) AS customer_decile

FROM customer_lifetime_value

ORDER BY customer_decile, lifetime_revenue DESC;


-- =====================================================
-- OLIST E-COMMERCE ANALYTICS
-- SQL BUSINESS ANALYSIS
-- =====================================================

-- Q1: Overall Business KPIs
-- Business Question:
-- What is the overall revenue, orders and customers?

-- [Paste Step 48 query here]


-- Q2: Monthly Revenue and MoM Growth
-- Business Question:
-- How does monthly revenue change over time?

-- [Paste Step 49 query here]


-- Q3: Top 10 Product Categories
-- Business Question:
-- Which categories generate the highest revenue?

-- [Paste Step 50 query here]


-- Q4: Revenue by Customer State
-- Business Question:
-- Which states contribute the highest revenue?

-- [Paste Step 51 query here]


-- Q5: Top 5 Categories in Each State
-- Business Question:
-- Which categories perform best in each state?

-- [Paste Step 52 query here]


-- Q6: Top 10 Sellers
-- Business Question:
-- Which sellers generate the highest revenue?

-- [Paste Step 53 query here]


-- Q7: Delivery Performance by State
-- Business Question:
-- Which states experience the longest delivery times?

-- [Paste Step 54 query here]


-- Q8: Late Delivery vs Review Score
-- Business Question:
-- Is late delivery associated with lower ratings?

-- [Paste Step 55 query here]


-- Q9: Payment Type Share
-- Business Question:
-- Which payment methods are most popular?

-- [Paste Step 56 query here]


-- Q10: Repeat vs One-Time Customers
-- Business Question:
-- How many customers purchase repeatedly?

-- [Paste Step 57 query here]


-- Q11: Cumulative Revenue
-- Business Question:
-- What is the accumulated revenue over time?

-- [Paste Step 58 query here]


-- Q12: Customer Acquisition Cohorts
-- Business Question:
-- How many new customers are acquired monthly?

-- [Paste Step 59 query here]


-- Q13: Customer Value Deciles
-- Business Question:
-- How is revenue distributed across customer values?

-- [Paste Step 60 query here]
