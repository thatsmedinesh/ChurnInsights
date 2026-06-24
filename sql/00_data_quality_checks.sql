-- ============================================================
-- ChurnInsights: 00_data_quality_checks.sql
-- Purpose : Validate data before any analysis begins
-- ============================================================

-- Row counts across all tables
SELECT 'customers' AS tbl, COUNT(*) FROM customers
UNION ALL SELECT 'subscriptions', COUNT(*) FROM subscriptions
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'support_tickets', COUNT(*) FROM support_tickets;

-- Null check on key customer fields
SELECT COUNT(*) AS null_rows
FROM customers
WHERE customer_name IS NULL OR email IS NULL OR signup_date IS NULL;

-- Duplicate primary key checks (expect 0 rows each)
SELECT customer_id, COUNT(*) FROM customers GROUP BY customer_id HAVING COUNT(*) > 1;
SELECT email, COUNT(*) FROM customers GROUP BY email HAVING COUNT(*) > 1;
SELECT subscription_id, COUNT(*) FROM subscriptions GROUP BY subscription_id HAVING COUNT(*) > 1;
SELECT payment_id, COUNT(*) FROM payments GROUP BY payment_id HAVING COUNT(*) > 1;
SELECT ticket_id, COUNT(*) FROM support_tickets GROUP BY ticket_id HAVING COUNT(*) > 1;

-- Category sanity checks (catch typos / unexpected values)
SELECT DISTINCT plan_type FROM customers;
SELECT DISTINCT gender FROM customers;
SELECT DISTINCT acquisition_channel FROM customers;
SELECT DISTINCT status FROM subscriptions;
SELECT DISTINCT payment_status FROM payments;
SELECT DISTINCT issue_category FROM support_tickets;
SELECT DISTINCT resolution_status FROM support_tickets;
SELECT DISTINCT severity FROM support_tickets;

-- Logical date check (expect 0 rows)
SELECT * FROM subscriptions WHERE end_date < start_date;

-- Negative / zero value check (expect 0 rows)
SELECT * FROM subscriptions WHERE monthly_fee <= 0;
SELECT * FROM payments WHERE amount <= 0;

-- Orphan foreign key checks (expect 0 rows each)
SELECT s.* FROM subscriptions s
LEFT JOIN customers c ON s.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT p.* FROM payments p
LEFT JOIN customers c ON p.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

SELECT p.* FROM payments p
LEFT JOIN subscriptions s ON p.subscription_id = s.subscription_id
WHERE s.subscription_id IS NULL;

SELECT t.* FROM support_tickets t
LEFT JOIN customers c ON t.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Note: this dataset is anchored to a fixed observation window
-- (Jan 2022 - Dec 2023). All "current date" style calculations
-- throughout this project use DATE '2023-12-31' as the reference
-- point instead of CURRENT_DATE, since the data does not extend
-- past that point.
