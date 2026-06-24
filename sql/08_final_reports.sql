-- ============================================================
-- ChurnInsights: 08_final_reports.sql
-- Purpose : Consolidated views — single source of truth for
--           any downstream BI tool (Excel, Power BI, Tableau)
-- NOTE    : Date-based calculations are anchored to
--           DATE '2023-12-31' (the dataset's observation end),
--           not CURRENT_DATE.
-- ============================================================

-- VIEW 1: customer_360_report
-- One row per customer — plan, revenue, support history, churn risk label
CREATE OR REPLACE VIEW customer_360_report AS
SELECT
    c.customer_id,
    c.customer_name,
    c.email,
    c.plan_type,
    c.acquisition_channel,
    c.city,
    c.signup_date,
    s.status,
    s.start_date AS sub_start,
    s.end_date   AS sub_end,
    s.monthly_fee,
    COALESCE(pay_stats.total_payments, 0)    AS total_payments,
    COALESCE(pay_stats.total_revenue, 0)     AS total_revenue,
    COALESCE(tick_stats.ticket_count, 0)     AS ticket_count,
    COALESCE(tick_stats.unresolved_count, 0) AS unresolved_tickets,
    CASE
        WHEN s.status = 'Churned' THEN 'Churned'
        WHEN s.plan_type = 'Premium'
             AND (EXTRACT(YEAR FROM AGE(DATE '2023-12-31', s.start_date)) * 12
                  + EXTRACT(MONTH FROM AGE(DATE '2023-12-31', s.start_date))) >= 12
             AND COALESCE(tick_stats.unresolved_count, 0) = 0 THEN 'Champion'
        WHEN s.plan_type = 'Basic'
             AND COALESCE(tick_stats.unresolved_count, 0) >= 1 THEN 'At Risk'
        ELSE 'Healthy'
    END AS churn_risk_label
FROM customers c
JOIN (
    SELECT DISTINCT ON (customer_id) *
    FROM subscriptions
    ORDER BY customer_id, start_date DESC
) s ON c.customer_id = s.customer_id
LEFT JOIN (
    SELECT customer_id,
           COUNT(*) AS total_payments,
           ROUND(SUM(CASE WHEN payment_status = 'Paid' THEN amount ELSE 0 END), 2) AS total_revenue
    FROM payments
    GROUP BY customer_id
) pay_stats ON c.customer_id = pay_stats.customer_id
LEFT JOIN (
    SELECT customer_id,
           COUNT(*) AS ticket_count,
           SUM(CASE WHEN resolution_status = 'Unresolved' THEN 1 ELSE 0 END) AS unresolved_count
    FROM support_tickets
    GROUP BY customer_id
) tick_stats ON c.customer_id = tick_stats.customer_id;

-- VIEW 2: monthly_business_dashboard
-- Month-by-month new / churned / net customers and MRR
CREATE OR REPLACE VIEW monthly_business_dashboard AS
WITH months AS (
    SELECT generate_series(
        '2022-01-01'::date, '2023-12-01'::date, '1 month'
    ) AS month_start
),
new_custs AS (
    SELECT
        TO_CHAR(c.signup_date, 'YYYY-MM') AS month,
        COUNT(*) AS new_customers,
        SUM(s.monthly_fee) AS new_mrr
    FROM customers c
    JOIN subscriptions s ON c.customer_id = s.customer_id
    GROUP BY month
),
churn_custs AS (
    SELECT
        TO_CHAR(end_date, 'YYYY-MM') AS month,
        COUNT(*) AS churned_customers,
        SUM(monthly_fee) AS churned_mrr
    FROM subscriptions
    WHERE status = 'Churned'
    GROUP BY month
)
SELECT
    TO_CHAR(m.month_start, 'YYYY-MM') AS month,
    COALESCE(nc.new_customers, 0) AS new_customers,
    COALESCE(cc.churned_customers, 0) AS churned_customers,
    COALESCE(nc.new_customers, 0) - COALESCE(cc.churned_customers, 0) AS net_customers,
    ROUND(COALESCE(nc.new_mrr, 0), 2) AS new_mrr,
    ROUND(COALESCE(cc.churned_mrr, 0), 2) AS churned_mrr,
    ROUND(COALESCE(nc.new_mrr, 0) - COALESCE(cc.churned_mrr, 0), 2) AS net_mrr,
    ROUND(SUM(COALESCE(nc.new_mrr, 0) - COALESCE(cc.churned_mrr, 0))
          OVER (ORDER BY m.month_start), 2) AS cumulative_mrr
FROM months m
LEFT JOIN new_custs nc ON TO_CHAR(m.month_start, 'YYYY-MM') = nc.month
LEFT JOIN churn_custs cc ON TO_CHAR(m.month_start, 'YYYY-MM') = cc.month
ORDER BY month;

-- VIEW 3: churn_reason_summary
-- Plan x cancellation reason, with revenue impact
CREATE OR REPLACE VIEW churn_reason_summary AS
SELECT
    plan_type,
    cancellation_reason,
    COUNT(*) AS count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM subscriptions WHERE status = 'Churned'), 2) AS pct_of_total_churn,
    ROUND(SUM(monthly_fee), 2) AS monthly_revenue_lost
FROM subscriptions
WHERE status = 'Churned'
GROUP BY plan_type, cancellation_reason
ORDER BY plan_type, count DESC;
