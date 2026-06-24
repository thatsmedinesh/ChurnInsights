# ChurnInsights — SaaS Subscription Churn Analysis

A SQL-driven analysis of subscription churn for a fictional global SaaS
company. Investigates who churns, why, when, and what it costs the
business — then translates those findings into specific retention
recommendations.

## Business problem

StreamLine SaaS knew customers were leaving, but not how many, why,
when in the customer lifecycle it happened, or what it was costing
the business in dollars. Without that picture, no team — product,
support, or finance — had a concrete place to focus retention effort.
This project turns "we're losing customers" into a specific,
quantified, and actionable plan.

## Tools used

- **PostgreSQL** — schema design, data validation, all analysis (CTEs,
  window functions, cohort logic, RFM segmentation, views)

## Project structure

```
ChurnInsights/
├── data/
│   ├── customers.csv
│   ├── subscriptions.csv
│   ├── payments.csv
│   └── support_tickets.csv
├── sql/
│   ├── 00_data_quality_checks.sql
│   ├── 01_create_database_tables.sql
│   ├── 02_eda.sql
│   ├── 03_churn_analysis.sql
│   ├── 04_revenue_analysis.sql
│   ├── 05_cohort_analysis.sql
│   ├── 06_segmentation.sql
│   ├── 07_support_impact.sql
│   └── 08_final_reports.sql
├── findings.md
└── README.md
```

## Analysis approach

1. **Data quality checks** — row counts, null checks, duplicate keys,
   category sanity checks, orphan foreign key checks. All checks pass clean.
2. **Exploratory analysis** — customer demographics, plan mix, acquisition
   channel mix, geographic distribution.
3. **Churn analysis** — overall and monthly churn rate, churn by plan /
   channel / age / city, cancellation reasons, voluntary vs involuntary
   churn, early-churn patterns, seasonality.
4. **Revenue analysis** — MRR, ARPU, LTV by plan, revenue lost to churn
   and failed payments, net MRR movement over time.
5. **Cohort analysis** — monthly cohort retention table (M1/M3/M6/M12),
   comparing early vs later signup cohorts to see if retention is
   improving as the product matures.
6. **Segmentation** — value tiers, an "At Risk" list (Basic plan +
   unresolved ticket + recent failed payment), a "Champion" list
   (long-tenured Premium customers with no issues), and RFM scoring.
7. **Support ticket impact** — whether ticket volume, severity, and
   resolution time correlate with churn.
8. **Final reporting views** — three consolidated SQL views
   (`customer_360_report`, `monthly_business_dashboard`,
   `churn_reason_summary`) that can feed directly into any BI tool.

## Key findings

*(See `findings.md` for the full breakdown with exact figures from
this run.)*

- A meaningful share of all churn happens within the first 90 days of
  signup, pointing to an onboarding problem rather than a long-term
  retention problem.
- The Basic plan churns at a notably higher rate than Standard or
  Premium, suggesting a pricing or perceived-value gap at the entry tier.
- Payment Failure (involuntary churn) accounts for a meaningful slice
  of all churn — this is revenue that is fully recoverable through
  payment-retry logic, not a true product or pricing problem.
- Customers with an unresolved support ticket churn at a significantly
  higher rate, and tend to churn within a short window of their last
  ticket — giving a clear, narrow window for a support or CS team to
  intervene.
- Retention for later signup cohorts differs from earlier cohorts,
  indicating the onboarding/product experience has shifted over time
  (see `findings.md` for direction and magnitude).

## Business recommendations

1. **Fix onboarding, not just retention** — the bulk of churn happens
   early; a stronger first-90-day experience addresses the single
   biggest churn driver in the data.
2. **Re-evaluate the Basic plan** — either reposition its pricing or
   add enough perceived value to close the churn gap with higher tiers.
3. **Automate payment recovery** — dunning emails and card-update
   reminders before cancellation can recover a meaningful share of
   "lost" revenue that was never actually a product problem.
4. **Tighten support SLAs** — an unresolved ticket is one of the
   strongest churn predictors in this dataset; resolving tickets
   faster, especially Billing issues, should reduce churn directly.
5. **Operationalize the At-Risk list** — hand the segmented at-risk
   customer list (Stage 5) directly to a retention or CS team for
   proactive outreach rather than waiting for cancellation.
6. **Build a Champion/referral program** — long-tenured, issue-free
   Premium customers are a low-cost source of high-quality referrals.

## How to reproduce

```bash
# 1. Create the database and tables
psql -U postgres -f sql/01_create_database_tables.sql

# 2. Load the CSV data (run inside psql, after connecting to churninsights)
\c churninsights
\copy customers FROM 'data/customers.csv' DELIMITER ',' CSV HEADER;
\copy subscriptions FROM 'data/subscriptions.csv' DELIMITER ',' CSV HEADER;
\copy payments FROM 'data/payments.csv' DELIMITER ',' CSV HEADER;
\copy support_tickets FROM 'data/support_tickets.csv' DELIMITER ',' CSV HEADER;

# 3. Run the analysis scripts in order (00 through 08)
```

## Notes on the data

This dataset was generated using an AI-assisted simulation script
built for this project — it is not a real company's data. The
generation rules were designed to mirror real-world SaaS churn
dynamics (plan-based churn skew, early-lifecycle attrition,
payment-failure clustering, ticket-to-churn correlation) so that the
analysis techniques, queries, and findings here transfer directly to
a real production dataset. All date-based calculations throughout the
SQL scripts are anchored to `DATE '2023-12-31'` (the dataset's fixed
observation end), not `CURRENT_DATE`, since the data does not extend
past that point.
