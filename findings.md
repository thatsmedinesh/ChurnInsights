# ChurnInsights — Findings & Recommendations

## Why this project

StreamLine SaaS knew it was losing customers, but nobody could say
exactly how many, why, or what it was costing the business. That's a
hard place to make decisions from. This document walks through what
the data actually showed once I dug into it, and what I think the
business should do about it.

## The short version

Churn itself is low in absolute terms — 5.5% of the customer base over
two years — but it's not random. A third of it happens in the first 90
days, the Basic plan churns at more than eight times the rate of
Premium, and nearly half of churned customers had an unresolved
support ticket sitting open when they left. None of that is a mystery
the business can't act on: it's an onboarding gap, a pricing/value gap
on one specific plan, and a support backlog that's quietly costing
revenue. Fixing those three things would address the large majority of
the churn that's actually happening.

---

## Who's in the data

The customer base is 1,000 people, signed up between January 2022 and
September 2023. Most of them sit on the Basic plan (43.2%), followed
by Standard (34.9%) and Premium (21.9%). The biggest acquisition
channel is Organic at 40.1%, followed by Paid at 30.3%, Referral at
19.9%, and Social at 9.7%. Geographically the customers are spread
across major cities in the US, UK, Canada, Europe, and Australia, with
New York leading at 112 customers, followed by London (91) and Los
Angeles (85). A quick pass for duplicate IDs, duplicate emails, and
broken foreign keys came back clean, so the analysis below is built on
solid ground. 423 customers have never opened a support ticket at all.

## How much churn, and where it's coming from

Across the full two years, 5.5% of customers have churned (55 out of
1,000, based on each customer's most recent subscription record). On
a per-subscription basis the picture sharpens: the Basic plan churns
at 7.9%, Standard at 6.0%, and Premium at just 0.9% — Basic churns
roughly 8-9x more often than Premium. By acquisition channel, Social
(9.3%) and Paid (7.9%) churn noticeably more than Organic (3.7%) and
Referral (4.5%), which lines up with the usual pattern of paid/social
traffic skewing toward lower-intent signups.

The bigger story is *when* people leave. A third of all churn (33.3%)
happens within the first 90 days of signing up — 19 of the 57 total
churned subscriptions. That's not a pricing problem or a competitor
problem on its own — that's an onboarding problem. People are deciding
the product isn't for them before they've really had a chance to use it.

When customers do cancel, the two most common reasons tie at 26.3%
each: "Feature" (something they needed wasn't there) and "Payment
Failure" (their card simply stopped working). Price follows at 19.3%.
Roughly a quarter of all churn (26.3%) is "involuntary" in the sense
that the customer didn't actively choose to leave — their payment
just failed and was never recovered. That distinction matters a lot,
because involuntary churn is the easiest kind to fix.

Subscriptions that end up churning last an average of 151 days before
they go, compared to 403 days for subscriptions that are still active
— a meaningful gap that backs up the early-churn pattern above.

## What churn is actually costing the business

Right now the active customer base generates $65,663 a month in
recurring revenue, with Premium contributing the most ($30,098/month)
despite having the fewest customers — a reminder that plan mix matters
more than headcount. Total revenue collected across the full period
was $880,902. Failed payments alone account for $79,165 of value that
was never actually collected, and $2,164 was refunded outright.

If the 11 customers who explicitly cited price as their reason for
leaving had instead stayed, that's about $739 a month, or roughly
$8,868 a year, sitting on the table — a modest but real number, and
one that's easy to recover with the right retention offer.

Looking at lifetime value by plan, Premium customers are worth far
more over their lifetime (~$1,893) than Standard (~$1,004) or Basic
(~$366) — which tracks with both their higher monthly fee and their
much lower churn rate. It's a reminder that the highest-value
customers aren't just paying the most each month — they're also the
ones who stay the longest.

## Does retention get better or worse over time

I built a cohort table tracking what share of each signup month's
customers were still active at 3, 6, and 12 months. Three-month
retention is consistently high and stable across the whole dataset —
every monthly cohort sits between roughly 95% and 100% at the 3-month
mark, with the January 2022 cohort the strongest (100%) and the
September 2023 cohort the softest (95.6%). Comparing the first half of
2022 to the first half of 2023 directly, 3-month retention is
essentially flat (98.9% vs 99.0%) — onboarding quality doesn't appear
to have meaningfully shifted as the company has grown.

One honest caveat: the 12-month retention figures for cohorts that
signed up in 2023 show as 0% in the raw table, but that's a data
artifact, not a real finding — those customers simply haven't reached
the 12-month mark yet within the dataset's Dec 2023 observation
window, so there's nothing to measure. Only the 2022 cohorts have
genuine 12-month figures, and those sit in the high 80s to mid 90s
range.

## Who the business should actually call right now

Rather than leave this as an abstract number, I built an actual list.
10 customers currently meet all three "at risk" criteria — they're on
the Basic plan, they have an unresolved support ticket, and they've
had a failed payment in the last three months. Combined, that's $290
in monthly revenue that's genuinely at risk of walking out the door
this quarter, and there's a name and a reason attached to every single
one of them.

On the flip side, 21 customers qualify as "Champions" — Premium plan,
over a year of tenure, no open complaints and no failed payments. A
broader RFM scoring approach across the whole customer base puts 108
customers in the Champion bracket, 787 in a healthy "Active" bracket,
and 99 in a "Lost" bracket worth re-engaging.

## Does support experience predict who leaves

Yes, and the relationship is clear. Customers who churned averaged
1.49 support tickets compared to 0.92 for customers who are still
active, and 45.5% of churned customers had an unresolved ticket
sitting open when they cancelled — nearly half. Severity matters too:
customers with a High-severity ticket on record churn at 12.0%,
compared to 7.0% for Medium and 8.5% for Low. On average, customers
churn just 53 days after their last support interaction, which is a
short window, but it's a real one for a support or CS team to act in.
Technical issues take the longest to resolve on average (3.5 days),
followed by Account (2.5) and Other (2.4); Billing is actually the
fastest category to close (1.6 days) — so billing's high churn
association isn't about slow resolution, it's about the issue itself.

## What I'd recommend

1. **Fix the first 90 days, not the whole funnel.** A third of all
   churn happens here. A better onboarding flow will move the needle
   more than anything else on this list.

2. **Treat involuntary churn as a billing fix, not a retention
   problem.** Over a quarter of churn is just a failed card. Dunning
   emails and card-update reminders recover revenue that a customer
   success team would otherwise chase for the wrong reason.

3. **Put a real SLA on support tickets, especially anything flagged
   High severity.** Given that nearly half of churned customers had an
   unresolved ticket, and churn follows within roughly seven weeks of
   the last interaction, closing tickets faster is a retention tool,
   not just a support metric.

4. **Give the at-risk list to whoever owns retention, today.** This
   isn't a future project — it's 10 named customers and $290 in MRR
   that a CS team could start calling this week.

5. **Reconsider what the Basic plan actually offers.** It churns at
   roughly 8-9x the rate of Premium. Either the price doesn't match
   the value at that tier, or it's attracting the wrong kind of
   customer in the first place.

6. **Build something around the Champion segment.** 21 long-tenured,
   issue-free Premium customers (and a broader pool of 108 by RFM
   score) are the cheapest source of new, high-quality customers the
   business already has — a referral program is the obvious next step.

---

## Where each number above came from

All figures in this document trace back to a specific SQL query in
the `sql/` folder. Stage 1 (`02_eda.sql`) covers the "who's in the
data" section; Stage 2 (`03_churn_analysis.sql`) covers churn rate and
timing; Stage 3 (`04_revenue_analysis.sql`) covers the revenue
figures; Stage 4 (`05_cohort_analysis.sql`) covers the retention
comparison; Stage 5 (`06_segmentation.sql`) covers the at-risk and
champion lists; Stage 6 (`07_support_impact.sql`) covers the support
ticket section. Anyone who wants to verify a number can open the
matching file and run the query themselves against the same data in
the `data/` folder.