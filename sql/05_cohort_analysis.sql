-- ============================================================
-- ChurnInsights: 05_cohort_analysis.sql
-- Purpose : Monthly cohort retention table + insights
-- NOTE    : All "months active" calculations are anchored to
--           DATE '2023-12-31' (the dataset's observation end),
--           not CURRENT_DATE, since the data does not extend
--           past that point.
-- ============================================================

-- Q36: Cohort retention table (M1 / M3 / M6 / M12)
WITH cohorts AS (
    SELECT customer_id, TO_CHAR(signup_date, 'YYYY-MM') AS cohort_month
    FROM customers
),
sub_activity AS (
    SELECT
        s.customer_id,
        EXTRACT(YEAR FROM AGE(COALESCE(s.end_date, DATE '2023-12-31'), c.signup_date)) * 12
        + EXTRACT(MONTH FROM AGE(COALESCE(s.end_date, DATE '2023-12-31'), c.signup_date)) AS months_active
    FROM subscriptions s
    JOIN customers c ON s.customer_id = c.customer_id
)
SELECT
    co.cohort_month,
    COUNT(DISTINCT co.customer_id) AS cohort_size,
    ROUND(SUM(CASE WHEN sa.months_active >= 1  THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT co.customer_id), 2) AS m1_retention,
    ROUND(SUM(CASE WHEN sa.months_active >= 3  THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT co.customer_id), 2) AS m3_retention,
    ROUND(SUM(CASE WHEN sa.months_active >= 6  THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT co.customer_id), 2) AS m6_retention,
    ROUND(SUM(CASE WHEN sa.months_active >= 12 THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT co.customer_id), 2) AS m12_retention
FROM cohorts co
LEFT JOIN sub_activity sa ON co.customer_id = sa.customer_id
GROUP BY co.cohort_month
ORDER BY co.cohort_month;

-- Q37: Best 3-month retention cohort
WITH cohorts AS (
    SELECT customer_id, TO_CHAR(signup_date, 'YYYY-MM') AS cohort_month
    FROM customers
),
sub_activity AS (
    SELECT s.customer_id,
           EXTRACT(YEAR FROM AGE(COALESCE(s.end_date, DATE '2023-12-31'), c.signup_date)) * 12
           + EXTRACT(MONTH FROM AGE(COALESCE(s.end_date, DATE '2023-12-31'), c.signup_date)) AS months_active
    FROM subscriptions s JOIN customers c ON s.customer_id = c.customer_id
)
SELECT
    co.cohort_month,
    COUNT(DISTINCT co.customer_id) AS cohort_size,
    ROUND(SUM(CASE WHEN sa.months_active >= 3 THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT co.customer_id), 2) AS m3_retention_pct
FROM cohorts co
LEFT JOIN sub_activity sa ON co.customer_id = sa.customer_id
GROUP BY co.cohort_month
ORDER BY m3_retention_pct DESC
LIMIT 1;

-- Q38: Worst 3-month retention cohort
WITH cohorts AS (
    SELECT customer_id, TO_CHAR(signup_date, 'YYYY-MM') AS cohort_month
    FROM customers
),
sub_activity AS (
    SELECT s.customer_id,
           EXTRACT(YEAR FROM AGE(COALESCE(s.end_date, DATE '2023-12-31'), c.signup_date)) * 12
           + EXTRACT(MONTH FROM AGE(COALESCE(s.end_date, DATE '2023-12-31'), c.signup_date)) AS months_active
    FROM subscriptions s JOIN customers c ON s.customer_id = c.customer_id
)
SELECT
    co.cohort_month,
    COUNT(DISTINCT co.customer_id) AS cohort_size,
    ROUND(SUM(CASE WHEN sa.months_active >= 3 THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT co.customer_id), 2) AS m3_retention_pct
FROM cohorts co
LEFT JOIN sub_activity sa ON co.customer_id = sa.customer_id
GROUP BY co.cohort_month
ORDER BY m3_retention_pct ASC
LIMIT 1;

-- Q39: Early cohorts (H1 2022) vs later cohorts (H1 2023) retention
WITH cohorts AS (
    SELECT customer_id, TO_CHAR(signup_date, 'YYYY-MM') AS cohort_month
    FROM customers
),
sub_activity AS (
    SELECT s.customer_id,
           EXTRACT(YEAR FROM AGE(COALESCE(s.end_date, DATE '2023-12-31'), c.signup_date)) * 12
           + EXTRACT(MONTH FROM AGE(COALESCE(s.end_date, DATE '2023-12-31'), c.signup_date)) AS months_active
    FROM subscriptions s JOIN customers c ON s.customer_id = c.customer_id
)
SELECT
    CASE
        WHEN co.cohort_month BETWEEN '2022-01' AND '2022-06' THEN 'H1 2022'
        WHEN co.cohort_month BETWEEN '2023-01' AND '2023-06' THEN 'H1 2023'
    END AS period,
    COUNT(DISTINCT co.customer_id) AS cohort_size,
    ROUND(SUM(CASE WHEN sa.months_active >= 3 THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT co.customer_id), 2) AS m3_retention_pct
FROM cohorts co
LEFT JOIN sub_activity sa ON co.customer_id = sa.customer_id
WHERE co.cohort_month BETWEEN '2022-01' AND '2022-06'
   OR co.cohort_month BETWEEN '2023-01' AND '2023-06'
GROUP BY period;

-- Q40: Average time-to-churn per cohort
SELECT
    TO_CHAR(c.signup_date, 'YYYY-MM') AS cohort_month,
    ROUND(AVG(
        EXTRACT(YEAR FROM AGE(s.end_date, c.signup_date)) * 12
        + EXTRACT(MONTH FROM AGE(s.end_date, c.signup_date))
    ), 1) AS avg_churn_month
FROM subscriptions s
JOIN customers c ON s.customer_id = c.customer_id
WHERE s.status = 'Churned'
GROUP BY cohort_month
ORDER BY cohort_month;
