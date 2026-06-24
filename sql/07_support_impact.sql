-- ============================================================
-- ChurnInsights: 07_support_impact.sql
-- Purpose : Support ticket impact on churn
-- ============================================================

-- Q46: Avg tickets per customer — churned vs active
SELECT
    s.status,
    ROUND(COUNT(st.ticket_id) * 1.0 / COUNT(DISTINCT c.customer_id), 2) AS avg_tickets
FROM customers c
JOIN subscriptions s ON c.customer_id = s.customer_id
LEFT JOIN support_tickets st ON c.customer_id = st.customer_id
WHERE s.status IN ('Active', 'Churned')
GROUP BY s.status;

-- Q47: % of churned customers who had an unresolved ticket
SELECT
    ROUND(
        SUM(CASE WHEN unresolved.customer_id IS NOT NULL THEN 1 ELSE 0 END) * 100.0
        / COUNT(DISTINCT s.customer_id), 2
    ) AS pct_churned_with_unresolved
FROM subscriptions s
LEFT JOIN (
    SELECT DISTINCT customer_id
    FROM support_tickets
    WHERE resolution_status = 'Unresolved'
) unresolved ON s.customer_id = unresolved.customer_id
WHERE s.status = 'Churned';

-- Q48: Churn rate by ticket severity
SELECT
    st.severity,
    COUNT(DISTINCT c.customer_id) AS customers,
    SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) AS churned,
    ROUND(SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT c.customer_id), 2) AS churn_rate_pct
FROM support_tickets st
JOIN customers c ON st.customer_id = c.customer_id
JOIN subscriptions s ON c.customer_id = s.customer_id
GROUP BY st.severity
ORDER BY churn_rate_pct DESC;

-- Q49: Avg resolution time by issue category
SELECT
    issue_category,
    ROUND(AVG(resolution_days), 2) AS avg_resolution_days
FROM support_tickets
WHERE resolution_status = 'Resolved'
GROUP BY issue_category
ORDER BY avg_resolution_days DESC;

-- Q50: Most common ticket category among customers who churned within 90 days
SELECT
    st.issue_category,
    COUNT(*) AS ticket_count
FROM support_tickets st
JOIN subscriptions s ON st.customer_id = s.customer_id
WHERE s.status = 'Churned'
  AND (s.end_date - s.start_date) <= 90
GROUP BY st.issue_category
ORDER BY ticket_count DESC;

-- Q51: Billing tickets vs churn rate
SELECT
    billing_tickets,
    COUNT(DISTINCT c.customer_id) AS customers,
    SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) AS churned,
    ROUND(SUM(CASE WHEN s.status = 'Churned' THEN 1 ELSE 0 END) * 100.0
          / COUNT(DISTINCT c.customer_id), 2) AS churn_rate_pct
FROM (
    SELECT customer_id,
           CASE
               WHEN SUM(CASE WHEN issue_category = 'Billing' THEN 1 ELSE 0 END) = 0 THEN '0 tickets'
               WHEN SUM(CASE WHEN issue_category = 'Billing' THEN 1 ELSE 0 END) = 1 THEN '1 ticket'
               ELSE '2+ tickets'
           END AS billing_tickets
    FROM support_tickets
    GROUP BY customer_id
) bt
JOIN customers c ON bt.customer_id = c.customer_id
JOIN subscriptions s ON c.customer_id = s.customer_id
GROUP BY billing_tickets
ORDER BY churn_rate_pct DESC;

-- Q52: Avg days between last ticket and churn date
SELECT
    ROUND(AVG(s.end_date - last_ticket.last_date), 1) AS avg_days_ticket_to_churn
FROM subscriptions s
JOIN (
    SELECT customer_id, MAX(ticket_date) AS last_date
    FROM support_tickets
    GROUP BY customer_id
) last_ticket ON s.customer_id = last_ticket.customer_id
WHERE s.status = 'Churned'
  AND last_ticket.last_date <= s.end_date;
