-- Check the grain before counting orders. IDs can repeat across customers.
SELECT COUNT(*) AS source_rows, COUNT(DISTINCT order_id) AS order_ids,
       COUNT(DISTINCT customer_id) AS customers,
       ROUND(SUM(amount), 2) AS sales, MIN(order_date) AS first_order,
       MAX(order_date) AS last_order
FROM orders;

SELECT COUNT(*) AS order_ids_used_by_multiple_customers
FROM (
    SELECT order_id FROM orders GROUP BY order_id
    HAVING COUNT(DISTINCT customer_id) > 1
);

-- A repeat buyer has two or more distinct orders in this sample year.
WITH buyers AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS frequency, SUM(amount) AS spend
    FROM orders GROUP BY customer_id
)
SELECT SUM(frequency >= 2) AS repeat_buyers,
       ROUND(100.0 * SUM(frequency >= 2) / COUNT(*), 2) AS repeat_buyer_pct,
       ROUND(SUM(CASE WHEN frequency >= 2 THEN spend ELSE 0 END), 2) AS repeat_sales,
       ROUND(100.0 * SUM(CASE WHEN frequency >= 2 THEN spend ELSE 0 END)
             / SUM(spend), 2) AS repeat_sales_pct
FROM buyers;

-- Compare each group's share of customers with its share of sales.
WITH buyers AS (
    SELECT customer_id, COUNT(DISTINCT order_id) AS frequency, SUM(amount) AS spend
    FROM orders GROUP BY customer_id
), bands AS (
    SELECT CASE WHEN frequency = 1 THEN '1'
                WHEN frequency <= 3 THEN '2 to 3'
                WHEN frequency <= 5 THEN '4 to 5'
                ELSE '6 or more' END AS orders_per_buyer,
           COUNT(*) AS buyers, SUM(spend) AS sales
    FROM buyers GROUP BY orders_per_buyer
)
SELECT orders_per_buyer, buyers, ROUND(sales, 2) AS sales,
       ROUND(100.0 * buyers / SUM(buyers) OVER (), 2) AS buyer_pct,
       ROUND(100.0 * sales / SUM(sales) OVER (), 2) AS sales_pct
FROM bands ORDER BY orders_per_buyer;
