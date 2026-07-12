-- ============================================================
-- FUNNEL ANALYSIS
-- Dataset: bigquery-public-data.ga4_obfuscated_sample_ecommerce
-- Goal: Count users at each funnel stage and calculate drop-off %
-- Funnel stages: page_view -> view_item -> add_to_cart -> begin_checkout -> purchase
-- ============================================================

-- STEP 1: Explore available event names in the dataset
SELECT
  event_name,
  COUNT(*) AS event_count
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
GROUP BY event_name
ORDER BY event_count DESC;


-- STEP 2: Count distinct users at each funnel stage
-- (fill in / adjust once Step 1 results confirm exact event names)
SELECT
  event_name,
  COUNT(DISTINCT user_pseudo_id) AS distinct_users
FROM `bigquery-public-data.ga4_obfuscated_sample_ecommerce.events_*`
WHERE event_name IN ('page_view', 'view_item', 'add_to_cart', 'begin_checkout', 'purchase')
GROUP BY event_name
ORDER BY distinct_users DESC;


-- STEP 2 RESULTS (actual, from BigQuery, GA4 sample e-commerce dataset):
-- page_view        269,792
-- view_item         61,252   (77.3% drop from page_view)
-- add_to_cart       12,545   (79.5% drop from view_item)  <-- biggest leak
-- begin_checkout     9,715   (22.6% drop from add_to_cart)
-- purchase           4,419   (54.5% drop from begin_checkout)  <-- second biggest leak
-- Overall conversion (page_view -> purchase): 1.64%

-- STEP 3: Calculate drop-off % between consecutive stages
-- (to be completed after Step 2 numbers are in — use LAG() window function
--  ordered by a custom funnel-stage rank to compute % change between stages)


-- ============================================================
-- NOTES / FINDINGS (fill in as you go)
-- ============================================================
-- Biggest drop-off stage: view_item -> add_to_cart (79.5% of users who view a product never add it to cart)
-- Second biggest drop-off stage: begin_checkout -> purchase (54.5% cart/checkout abandonment)
-- Overall conversion rate (view -> purchase): 1.64% (page_view to purchase)
