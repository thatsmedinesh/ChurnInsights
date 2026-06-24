-- ============================================================
-- ChurnInsights: 03_churn_analysis.sql
-- Purpose : Core churn metrics — overall, by segment, by trend
-- ============================================================

-- Q10: Overall churn rate
SELECT
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(CASE WHEN status = 'Churned' THEN 1 ELSE 0 END) AS churned,
    ROUND(SUM(CASE WHEN status = 'Churned' THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT customer_id), 2) AS churn_rate_pct
FROM (
    SELECT DISTINCT ON (customer_id) customer_id, status
    FROM subscriptions
    ORDER BY customer_id, start_date DESC
) latest;

-- Q11: Monthly churn rate trend, Jan 2022 - Dec 2023
WITH months AS (
    SELECT generate_series(
        '2022-01-01'::date, '2023-12-01'::date, '1 month'
    ) AS month_start
),
monthly_active AS (
    SELECT
        m.month_start,
        COUNT(DISTINCT s.customer_id) AS active_start
    FROM months m
    JOIN subscriptions s
      ON s.start_date <= m.month_start
      AND (s.end_date IS NULL OR s.end_date >= m.month_start)
    GROUP BY m.month_start
),
monthly_churn AS (
    SELECT
        DATE_TRUNC('month', end_date) AS month_start,
        COUNT(*) AS churned_customers
    FROM subscriptions
    WHERE status = 'Churned'
    GROUP BY month_start
)
SELECT
    TO_CHAR(ma.month_start, 'YYYY-MM') AS month,
    ma.active_start,
    COALESCE(mc.churned_customers, 0) AS churned,
    ROUND(COALESCE(mc.churned_customers, 0) * 100.0 / NULLIF(ma.active_start, 0), 2) AS monthly_churn_pct
FROM monthly_active ma
LEFT JOIN monthly_churn mc ON ma.month_start = mc.month_start
ORDER BY ma.month_start;

-- Q12: Churn rate by plan type
SELECT
    plan_type,
    COUNT(*) AS total,
    SUM(CASE WHEN status = 'Churned' THEN 1 ELSE 0 END) AS churned,
    ROUND(SUM(CASE WHEN status = 'Churned' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM subscriptions
GROUP BY plan_type
ORDER BY churn_rate_pct DESC;

-- Q13: Churn rate by acquisition channel
SELECT
    c.acquisition_channel,
    COUNT(DISTINCT c.customer_id) AS total,
    SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) AS churned,
    ROUND(SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT c.customer_id), 2) AS churn_rate_pct
FROM customers c
JOIN subscriptions s ON c.customer_id = s.customer_id
GROUP BY c.acquisition_channel
ORDER BY churn_rate_pct DESC;

-- Q14: Churn rate by gender
SELECT
    c.gender,
    COUNT(DISTINCT c.customer_id) AS total,
    SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) AS churned,
    ROUND(SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT c.customer_id), 2) AS churn_rate_pct
FROM customers c
JOIN subscriptions s ON c.customer_id = s.customer_id
GROUP BY c.gender;

-- Q15: Churn rate by age group
SELECT
    CASE
        WHEN c.age BETWEEN 18 AND 25 THEN '18-25'
        WHEN c.age BETWEEN 26 AND 35 THEN '26-35'
        WHEN c.age BETWEEN 36 AND 45 THEN '36-45'
        ELSE '46+'
    END AS age_group,
    COUNT(DISTINCT c.customer_id) AS total,
    SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) AS churned,
    ROUND(SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT c.customer_id), 2) AS churn_rate_pct
FROM customers c
JOIN subscriptions s ON c.customer_id = s.customer_id
GROUP BY age_group
ORDER BY churn_rate_pct DESC;

-- Q16: Churn rate by city (top 10 by total customers)
SELECT
    c.city,
    COUNT(DISTINCT c.customer_id) AS total,
    SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) AS churned,
    ROUND(SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT c.customer_id), 2) AS churn_rate_pct
FROM customers c
JOIN subscriptions s ON c.customer_id = s.customer_id
GROUP BY c.city
ORDER BY total DESC
LIMIT 10;

-- Q17: Top cancellation reasons
SELECT
    cancellation_reason,
    COUNT(*) AS count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM subscriptions WHERE status = 'Churned'), 2) AS pct
FROM subscriptions
WHERE status = 'Churned'
GROUP BY cancellation_reason
ORDER BY count DESC;

-- Q18: Voluntary vs involuntary churn
SELECT
    CASE WHEN cancellation_reason = 'Payment Failure' THEN 'Involuntary' ELSE 'Voluntary' END AS churn_type,
    COUNT(*) AS count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM subscriptions WHERE status = 'Churned'), 2) AS pct
FROM subscriptions
WHERE status = 'Churned'
GROUP BY churn_type;

-- Q19: Avg subscription length — churned vs active
-- NOTE: anchored to DATE '2023-12-31' (dataset's observation end), not CURRENT_DATE
SELECT
    status,
    ROUND(AVG(COALESCE(end_date, DATE '2023-12-31') - start_date), 1) AS avg_days
FROM subscriptions
WHERE status IN ('Active', 'Churned')
GROUP BY status;

-- Q20: Early churn — 30/60/90 day buckets
SELECT
    SUM(CASE WHEN (end_date - start_date) <= 30 THEN 1 ELSE 0 END) AS churned_30d,
    SUM(CASE WHEN (end_date - start_date) <= 60 THEN 1 ELSE 0 END) AS churned_60d,
    SUM(CASE WHEN (end_date - start_date) <= 90 THEN 1 ELSE 0 END) AS churned_90d,
    COUNT(*) AS total_churned
FROM subscriptions
WHERE status = 'Churned';

-- Q21: % of churn in first 90 days
SELECT
    ROUND(SUM(CASE WHEN (end_date - start_date) <= 90 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS early_churn_pct
FROM subscriptions
WHERE status = 'Churned';

-- Q22: Rolling 3-month churn trend
SELECT
    TO_CHAR(end_date, 'YYYY-MM') AS churn_month,
    COUNT(*) AS churned,
    ROUND(AVG(COUNT(*)) OVER (
        ORDER BY TO_CHAR(end_date, 'YYYY-MM')
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ), 2) AS rolling_3m_avg
FROM subscriptions
WHERE status = 'Churned'
GROUP BY churn_month
ORDER BY churn_month;

-- Q23: Seasonality — churn by calendar month
SELECT
    EXTRACT(MONTH FROM end_date) AS month_num,
    TO_CHAR(end_date, 'Month') AS month_name,
    COUNT(*) AS churned
FROM subscriptions
WHERE status = 'Churned'
GROUP BY month_num, month_name
ORDER BY churned DESC;
