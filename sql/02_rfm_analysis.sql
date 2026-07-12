-- ============================================================
-- RFM ANALYSIS (Recency, Frequency, Monetary)
-- Dataset: bigquery-public-data.ga4_obfuscated_sample_ecommerce
-- Goal: Score and segment users based on purchase behavior
-- ============================================================

-- STEP 1: Build a base table of purchases per user
WITH purchases AS (
  SELECT
    user_pseudo_id,
    PARSE_DATE('%Y%m%d', event_date) AS purchase_date,
    (SELECT COALESCE(value.int_value, value.float_value, value.double_value)
     FROM UNNEST(event_params) WHERE key = 'value') AS purchase_value
  FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
  WHERE event_name = 'purchase'
),

-- STEP 2: Calculate Recency, Frequency, Monetary per user
customer_summary AS (
  SELECT
    user_pseudo_id,
    DATE_DIFF((SELECT MAX(purchase_date) FROM purchases), MAX(purchase_date), DAY) AS recency_days,
    COUNT(*) AS frequency,
    SUM(purchase_value) AS monetary
  FROM purchases
  GROUP BY user_pseudo_id
),

-- STEP 3: Score each metric 1-5 using NTILE(5)
rfm_scores AS (
  SELECT
    user_pseudo_id,
    recency_days, frequency, monetary,
    NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
    NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
    NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
  FROM customer_summary
),

-- STEP 4: Combine scores into named segments
-- NOTE: order matters in a CASE statement - it stops at the first match.
-- "At Risk" must be checked before "Loyal Customers", otherwise a customer
-- with high frequency/monetary but very poor recency gets wrongly labeled
-- Loyal instead of At Risk.
segmented AS (
  SELECT
    *,
    CASE
      WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
      WHEN r_score <= 2 AND (f_score >= 3 OR m_score >= 3) THEN 'At Risk'
      WHEN f_score >= 4 AND m_score >= 4 THEN 'Loyal Customers'
      WHEN r_score <= 2 AND f_score <= 2 AND m_score <= 2 THEN 'Lost'
      WHEN r_score >= 4 AND f_score <= 2 THEN 'New Customers'
      ELSE 'Needs Attention'
    END AS segment
  FROM rfm_scores
)

-- STEP 5: Aggregate — customer count and revenue share per segment
SELECT
  segment,
  COUNT(*) AS customer_count,
  ROUND(SUM(monetary), 2) AS total_revenue,
  ROUND(100 * SUM(monetary) / SUM(SUM(monetary)) OVER (), 1) AS pct_of_revenue
FROM segmented
GROUP BY segment
ORDER BY total_revenue DESC;


-- ============================================================
-- NOTES / FINDINGS (fill in as you go)
-- ============================================================
-- RESULTS (actual, from BigQuery, GA4 sample e-commerce dataset):
-- segment           customer_count   total_revenue   pct_of_revenue
-- At Risk           1478             148,444.80      41.0%
-- Needs Attention   1424             75,451.54        20.8%
-- Champions         313              53,037.85        14.6%
-- New Customers     715              40,265.67        11.1%
-- Loyal Customers   199              38,899.67        10.7%
-- Lost              290              6,104.13          1.7%
-- Total: 4,419 customers (matches funnel purchase count - good sanity check)
--
-- Top segment and its % contribution to revenue:
-- At Risk holds the largest revenue share (41%) despite being only 33% of customers -
-- the single biggest retention priority in this dataset.
--
-- At-risk segment size and value:
-- 1,478 customers (33% of purchasers), $148,444.80 (41% of total revenue).
-- These are customers who were previously valuable (high frequency or monetary)
-- but have not purchased recently - prime candidates for a win-back campaign.
--
-- Secondary finding: Champions (7% of customers) and Loyal Customers (4.5% of customers)
-- together hold 25.3% of revenue - both segments generate revenue disproportionate
-- to their size and are worth retaining with loyalty incentives.
