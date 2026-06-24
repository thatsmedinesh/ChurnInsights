-- ============================================================
-- ChurnInsights: 02_eda.sql
-- Purpose : Exploratory Data Analysis — understand the dataset
-- ============================================================

-- Q1: Total customers by current status (Active/Churned/Paused)
SELECT
    s.status,
    COUNT(*) AS customers
FROM (
    SELECT DISTINCT ON (customer_id) customer_id, status
    FROM subscriptions
    ORDER BY customer_id, start_date DESC
) s
GROUP BY s.status
ORDER BY customers DESC;

-- Q2: Distribution by plan type
SELECT
    plan_type,
    COUNT(*) AS customers,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customers), 2) AS pct
FROM customers
GROUP BY plan_type
ORDER BY customers DESC;

-- Q3: Distribution by acquisition channel
SELECT
    acquisition_channel,
    COUNT(*) AS customers,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customers), 2) AS pct
FROM customers
GROUP BY acquisition_channel
ORDER BY customers DESC;

-- Q4: Age distribution grouped into bands
SELECT
    CASE
        WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        ELSE '46+'
    END AS age_group,
    COUNT(*) AS customers
FROM customers
GROUP BY age_group
ORDER BY age_group;

-- Q5: Top 10 cities by customer count
SELECT city, COUNT(*) AS customers
FROM customers
GROUP BY city
ORDER BY customers DESC
LIMIT 10;

-- Q6: Gender split
SELECT
    gender,
    COUNT(*) AS customers,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM customers), 2) AS pct
FROM customers
GROUP BY gender;

-- Q7: Date range of dataset
SELECT
    MIN(signup_date) AS earliest_signup,
    MAX(signup_date) AS latest_signup
FROM customers;

-- Q8: Duplicate check (expect 0 rows)
SELECT customer_id, COUNT(*) FROM customers GROUP BY customer_id HAVING COUNT(*) > 1;
SELECT email, COUNT(*) FROM customers GROUP BY email HAVING COUNT(*) > 1;

-- Q9: Customers with zero support tickets
SELECT COUNT(*) AS customers_no_tickets
FROM customers c
LEFT JOIN support_tickets st ON c.customer_id = st.customer_id
WHERE st.ticket_id IS NULL;
