-- ============================================================
-- ChurnInsights: 01_create_database_tables.sql (PostgreSQL)
-- Run CREATE DATABASE separately, then connect to it before
-- running the CREATE TABLE statements below.
-- ============================================================

CREATE DATABASE churninsights;


\c churninsights


CREATE TABLE customers (
    customer_id          INT             PRIMARY KEY,
    customer_name        VARCHAR(100)    NOT NULL,
    email                VARCHAR(150)    NOT NULL UNIQUE,
    age                  INT             NOT NULL,
    gender               VARCHAR(10)     NOT NULL,
    city                 VARCHAR(100)    NOT NULL,
    signup_date          DATE            NOT NULL,
    plan_type            VARCHAR(20)     NOT NULL,
    acquisition_channel  VARCHAR(30)     NOT NULL
);


CREATE TABLE subscriptions (
    subscription_id      INT             PRIMARY KEY,
    customer_id          INT             NOT NULL REFERENCES customers(customer_id),
    plan_type            VARCHAR(20)     NOT NULL,
    start_date            DATE            NOT NULL,
    end_date             DATE,                       -- NULL = still active
    status                VARCHAR(20)     NOT NULL,   -- Active / Churned / Paused
    monthly_fee           NUMERIC(10,2)   NOT NULL,
    cancellation_reason   VARCHAR(50)                 -- NULL if active
);


CREATE TABLE payments (
    payment_id            INT             PRIMARY KEY,
    customer_id           INT             NOT NULL REFERENCES customers(customer_id),
    subscription_id       INT             NOT NULL REFERENCES subscriptions(subscription_id),
    payment_date          DATE            NOT NULL,
    amount                 NUMERIC(10,2)   NOT NULL,
    payment_status         VARCHAR(20)     NOT NULL    -- Paid / Failed / Refunded
);


CREATE TABLE support_tickets (
    ticket_id             INT             PRIMARY KEY,
    customer_id           INT             NOT NULL REFERENCES customers(customer_id),
    ticket_date            DATE            NOT NULL,
    issue_category         VARCHAR(50)     NOT NULL,   -- Billing/Technical/Feature Request/Account/Other
    resolution_status      VARCHAR(20)     NOT NULL,   -- Resolved/Unresolved/Pending
    resolution_days        INT,                        -- NULL if Unresolved/Pending
    severity                VARCHAR(10)     NOT NULL    -- Low/Medium/High
);
