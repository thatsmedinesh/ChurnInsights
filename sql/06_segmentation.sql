-- ============================================================
-- ChurnInsights: 06_segmentation.sql
-- Purpose : Customer segments — value, at-risk, champions, RFM
-- NOTE    : Date-based calculations are anchored to
--           DATE '2023-12-31' (the dataset's observation end),
--           not CURRENT_DATE.
-- ============================================================

-- Q41: Value segments by total payments
WITH cust_revenue AS (
    SELECT customer_id, SUM(amount) AS total_paid
    FROM payments
    WHERE payment_status = 'Paid'
    GROUP BY customer_id
)
SELECT
    CASE
        WHEN total_paid > 1000 THEN 'High Value'
        WHEN total_paid >= 300 THEN 'Mid Value'
        ELSE 'Low Value'
    END AS segment,
    COUNT(*) AS customers,
    ROUND(SUM(total_paid), 2) AS total_revenue
FROM cust_revenue
GROUP BY segment
ORDER BY total_revenue DESC;

-- Q42: At-Risk customers (Basic plan + unresolved ticket + recent failed payment)
SELECT
    c.customer_id,
    c.customer_name,
    s.plan_type,
    s.monthly_fee AS mrr_at_risk
FROM customers c
JOIN subscriptions s ON c.customer_id = s.customer_id AND s.status = 'Active'
WHERE s.plan_type = 'Basic'
  AND EXISTS (
      SELECT 1 FROM support_tickets st
      WHERE st.customer_id = c.customer_id
        AND st.resolution_status = 'Unresolved'
  )
  AND EXISTS (
      SELECT 1 FROM payments p
      WHERE p.customer_id = c.customer_id
        AND p.payment_status = 'Failed'
        AND p.payment_date >= DATE '2023-12-31' - INTERVAL '3 months'
  );

-- At-Risk summary count + MRR exposure
SELECT
    COUNT(*) AS at_risk_customers,
    ROUND(SUM(s.monthly_fee), 2) AS mrr_at_risk
FROM customers c
JOIN subscriptions s ON c.customer_id = s.customer_id AND s.status = 'Active'
WHERE s.plan_type = 'Basic'
  AND EXISTS (SELECT 1 FROM support_tickets st WHERE st.customer_id = c.customer_id AND st.resolution_status = 'Unresolved')
  AND EXISTS (SELECT 1 FROM payments p WHERE p.customer_id = c.customer_id AND p.payment_status = 'Failed'
              AND p.payment_date >= DATE '2023-12-31' - INTERVAL '3 months');

-- Q43: Champion customers (Premium, 12+ months tenure, no issues)
SELECT
    c.customer_id,
    c.customer_name,
    s.start_date,
    EXTRACT(YEAR FROM AGE(DATE '2023-12-31', s.start_date)) * 12
    + EXTRACT(MONTH FROM AGE(DATE '2023-12-31', s.start_date)) AS months_subscribed
FROM customers c
JOIN subscriptions s ON c.customer_id = s.customer_id
WHERE s.status = 'Active'
  AND s.plan_type = 'Premium'
  AND (EXTRACT(YEAR FROM AGE(DATE '2023-12-31', s.start_date)) * 12
       + EXTRACT(MONTH FROM AGE(DATE '2023-12-31', s.start_date))) >= 12
  AND NOT EXISTS (SELECT 1 FROM payments p WHERE p.customer_id = c.customer_id AND p.payment_status = 'Failed')
  AND NOT EXISTS (SELECT 1 FROM support_tickets st WHERE st.customer_id = c.customer_id AND st.resolution_status = 'Unresolved');

-- Q44: Cross-tab — plan type x cancellation reason
SELECT
    plan_type,
    cancellation_reason,
    COUNT(*) AS count
FROM subscriptions
WHERE status = 'Churned'
GROUP BY plan_type, cancellation_reason
ORDER BY plan_type, count DESC;

-- Q45: RFM segmentation (Recency, Frequency, Monetary)
WITH rfm AS (
    SELECT
        customer_id,
        DATE '2023-12-31' - MAX(payment_date) AS recency,
        COUNT(*) AS frequency,
        SUM(amount) AS monetary
    FROM payments
    WHERE payment_status = 'Paid'
    GROUP BY customer_id
),
rfm_ranked AS (
    SELECT *,
           NTILE(5) OVER (ORDER BY recency ASC)    AS r_score,
           NTILE(5) OVER (ORDER BY frequency DESC)  AS f_score,
           NTILE(5) OVER (ORDER BY monetary DESC)   AS m_score
    FROM rfm
),
rfm_total AS (
    SELECT *, (r_score + f_score + m_score) AS rfm_total
    FROM rfm_ranked
)
SELECT
    customer_id, recency, frequency, ROUND(monetary, 2) AS monetary,
    rfm_total,
    CASE
        WHEN rfm_total >= 13 THEN 'Champion'
        WHEN rfm_total <= 5  THEN 'Lost'
        ELSE 'Active'
    END AS rfm_label
FROM rfm_total
ORDER BY rfm_total DESC;
