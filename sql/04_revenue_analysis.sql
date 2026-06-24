-- ============================================================
-- ChurnInsights: 04_revenue_analysis.sql
-- Purpose : MRR, LTV, revenue lost, ARPU
-- ============================================================

-- Q24: Current MRR from active customers
SELECT
    ROUND(SUM(monthly_fee), 2) AS current_mrr
FROM subscriptions
WHERE status = 'Active';

-- Q25: MRR breakdown by plan
SELECT
    plan_type,
    COUNT(*) AS active_customers,
    ROUND(SUM(monthly_fee), 2) AS plan_mrr
FROM subscriptions
WHERE status = 'Active'
GROUP BY plan_type
ORDER BY plan_mrr DESC;

-- Q26: Monthly churned MRR (revenue lost each month)
SELECT
    TO_CHAR(end_date, 'YYYY-MM') AS churn_month,
    COUNT(*) AS customers_churned,
    ROUND(SUM(monthly_fee), 2) AS mrr_lost
FROM subscriptions
WHERE status = 'Churned'
  AND end_date IS NOT NULL
GROUP BY churn_month
ORDER BY churn_month;

-- Q27: Cumulative revenue lost to churn
SELECT
    churn_month,
    mrr_lost,
    ROUND(SUM(mrr_lost) OVER (ORDER BY churn_month), 2) AS cumulative_mrr_lost
FROM (
    SELECT
        TO_CHAR(end_date, 'YYYY-MM') AS churn_month,
        SUM(monthly_fee) AS mrr_lost
    FROM subscriptions
    WHERE status = 'Churned'
    GROUP BY churn_month
) t
ORDER BY churn_month;

-- Q28: ARPU overall and by plan
SELECT 'Overall' AS plan_type,
       ROUND(SUM(monthly_fee) / COUNT(*), 2) AS arpu
FROM subscriptions WHERE status = 'Active'
UNION ALL
SELECT plan_type,
       ROUND(AVG(monthly_fee), 2) AS arpu
FROM subscriptions WHERE status = 'Active'
GROUP BY plan_type;

-- Q29: Total revenue collected (Paid payments)
SELECT ROUND(SUM(amount), 2) AS total_revenue_collected
FROM payments
WHERE payment_status = 'Paid';

-- Q30: Revenue lost to failed payments
SELECT ROUND(SUM(amount), 2) AS failed_payment_revenue
FROM payments
WHERE payment_status = 'Failed';

-- Q31: Total refunded amount
SELECT ROUND(SUM(amount), 2) AS total_refunded
FROM payments
WHERE payment_status = 'Refunded';

-- Q32: LTV by plan type
-- NOTE: anchored to DATE '2023-12-31' (dataset's observation end), not CURRENT_DATE
SELECT
    plan_type,
    ROUND(AVG(monthly_fee), 2) AS arpu,
    ROUND(AVG(COALESCE(end_date, DATE '2023-12-31') - start_date) / 30.0, 1) AS avg_lifespan_months,
    ROUND(
        AVG(monthly_fee) * AVG((COALESCE(end_date, DATE '2023-12-31') - start_date) / 30.0), 2
    ) AS ltv
FROM subscriptions
GROUP BY plan_type
ORDER BY ltv DESC;

-- Q33: Net MRR movement monthly (New MRR - Churned MRR)
WITH new_mrr AS (
    SELECT TO_CHAR(start_date, 'YYYY-MM') AS month, SUM(monthly_fee) AS new_mrr
    FROM subscriptions
    GROUP BY month
),
churned_mrr AS (
    SELECT TO_CHAR(end_date, 'YYYY-MM') AS month, SUM(monthly_fee) AS churned_mrr
    FROM subscriptions WHERE status = 'Churned'
    GROUP BY month
)
SELECT
    n.month,
    ROUND(n.new_mrr, 2) AS new_mrr,
    ROUND(COALESCE(c.churned_mrr, 0), 2) AS churned_mrr,
    ROUND(n.new_mrr - COALESCE(c.churned_mrr, 0), 2) AS net_mrr
FROM new_mrr n
LEFT JOIN churned_mrr c ON n.month = c.month
ORDER BY n.month;

-- Q34: Which plan generates most total lifetime revenue
SELECT
    s.plan_type,
    ROUND(SUM(p.amount), 2) AS total_lifetime_revenue
FROM payments p
JOIN subscriptions s ON p.subscription_id = s.subscription_id
WHERE p.payment_status = 'Paid'
GROUP BY s.plan_type
ORDER BY total_lifetime_revenue DESC;

-- Q35: Revenue recoverable if Price-driven churn were retained
SELECT
    ROUND(COUNT(*) * AVG(monthly_fee), 2) AS monthly_mrr_recoverable,
    ROUND(COUNT(*) * AVG(monthly_fee) * 12, 2) AS annual_mrr_recoverable
FROM subscriptions
WHERE status = 'Churned'
  AND cancellation_reason = 'Price';
