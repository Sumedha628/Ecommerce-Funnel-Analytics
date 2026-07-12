-- ============================================================
-- COHORT ANALYSIS
-- Dataset: bigquery-public-data.ga4_obfuscated_sample_ecommerce
-- Goal: Group users by first-purchase month, track repeat-purchase rate over time
-- ============================================================

-- STEP 1: Find each user's first purchase month (this defines their cohort)
-- STEP 2: For each user, find all purchase months
-- and calculate "months since first purchase" for each one
-- STEP 3: Count active users per cohort per month-since-first-purchase
-- and calculate retention % relative to the cohort's starting size

WITH purchases AS (
  SELECT
    user_pseudo_id,
    PARSE_DATE('%Y%m%d', event_date) AS purchase_date
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name = 'purchase'
),
first_purchase AS (
  SELECT
    user_pseudo_id,
    DATE_TRUNC(MIN(purchase_date), MONTH) AS cohort_month
  FROM purchases
  GROUP BY user_pseudo_id
),
activity AS (
  SELECT DISTINCT
    p.user_pseudo_id,
    f.cohort_month,
    DATE_TRUNC(p.purchase_date, MONTH) AS activity_month
  FROM purchases p
  JOIN first_purchase f ON p.user_pseudo_id = f.user_pseudo_id
),
cohort_activity AS (
  SELECT
    cohort_month,
    DATE_DIFF(activity_month, cohort_month, MONTH) AS months_since_first_purchase,
    COUNT(DISTINCT user_pseudo_id) AS active_customers
  FROM activity
  GROUP BY cohort_month, months_since_first_purchase
),
cohort_size AS (
  SELECT cohort_month, active_customers AS cohort_total
  FROM cohort_activity
  WHERE months_since_first_purchase = 0
)
SELECT
  a.cohort_month,
  a.months_since_first_purchase,
  a.active_customers,
  s.cohort_total,
  ROUND(100 * a.active_customers / s.cohort_total, 1) AS retention_pct
FROM cohort_activity a
JOIN cohort_size s ON a.cohort_month = s.cohort_month
ORDER BY a.cohort_month, a.months_since_first_purchase;


-- ============================================================
-- NOTES / FINDINGS (fill in as you go)
-- ============================================================
-- RESULTS (actual, from BigQuery, GA4 sample e-commerce dataset):
-- Dataset spans only Nov 2020 - Jan 2021 (3 months) - limits analysis to short-term retention
--
-- Nov 2020 cohort (1,532 customers): 100% -> 6.4% (month 1) -> 0.9% (month 2)
-- Dec 2020 cohort (1,877 customers): 100% -> 2.4% (month 1)
-- Jan 2021 cohort (1,010 customers): 100% (no month 1 data yet - last month in dataset)
--
-- Best-performing cohort: November (6.4% month-1 retention vs December's 2.4%)
-- Overall retention trend: Very low, drops off almost completely after month 1.
-- This indicates a one-and-done purchase pattern rather than a repeat-purchase business -
-- most customers buy once (likely around a holiday/gift moment) and do not return.
-- This strengthens the case for the "At Risk" RFM segment (41% of revenue) as a
-- priority: without active retention efforts, most revenue from new customers is
-- unlikely to repeat naturally.
