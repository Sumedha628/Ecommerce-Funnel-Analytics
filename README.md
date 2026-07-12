# Customer Journey & Revenue Optimization - E-Commerce Analytics

Funnel, RFM, and Cohort analysis to find where customers drop off, who the most valuable customers are, and how well the business retains them.

## 🧩 Business Problem

An e-commerce brand is getting customers, but a lot of them drop off before purchasing, and many who do buy never come back. This project digs into transaction data to find out where the drop-off happens, which customers are worth the most, and whether the business is actually holding on to them.

## 🎯 Approach

- **Funnel Analysis** — Where do customers drop off before buying? → Fixes the conversion problem
- **RFM Analysis** — Who are the most valuable customers? → Fixes the targeting problem
- **Cohort Analysis** — Are we retaining customers over time? → Fixes the retention problem

Together, these three cover the full customer lifecycle — from first visit, to purchase, to whether they come back.

## 📊 Dataset

- **Source**: [GA4 obfuscated sample e-commerce dataset](https://console.cloud.google.com/marketplace/product/bigquery-public-data/ga4-obfuscated-sample-ecommerce) — Google BigQuery public dataset, real event-level data from the Google Merchandise Store
- **Size**: Millions of raw events, covering 269,792 unique site visitors
- **Time period**: November 2020 – January 2021 (3 months)
- **Fields used**: `user_pseudo_id`, `event_name`, `event_date`, `event_timestamp`, `event_params` (nested field containing purchase value)
- **Note**: This is real behavioral data from Google's own store, not a named Indian brand — granular, event-level funnel data isn't publicly available for any e-commerce company since it's commercially sensitive. The dataset was chosen specifically because it provides genuine, unmodified funnel events (page views, cart adds, checkouts, purchases), which let every metric in this project be calculated from real data rather than simulated.

## 🛠️ Tools

- **Google BigQuery** — hosting and querying the dataset (SQL, window functions, nested field extraction)
- **SQL** — funnel, RFM, and cohort logic (CTEs, `NTILE`, `DATE_DIFF`, `CASE`)
- **Power BI** — dashboard and visualization (native BigQuery connector)

## 🔍 What I Did

1. Explored the raw event data in BigQuery to identify the 5 funnel-relevant event types out of 17 total event types in the dataset
2. **Funnel**: Counted distinct users at each stage (page_view → view_item → add_to_cart → begin_checkout → purchase) and calculated drop-off % between each stage
3. **RFM**: Extracted purchase value from GA4's nested `event_params` field, calculated Recency/Frequency/Monetary per customer using window functions, scored each 1–5 with `NTILE(5)`, and segmented customers into 6 groups (Champions, Loyal, At Risk, Lost, New, Needs Attention) using a `CASE` statement
4. **Cohort**: Grouped customers by the month of their first purchase, tracked how many customers from each cohort returned in later months, and calculated retention % relative to each cohort's starting size
5. Connected Power BI directly to BigQuery (via custom SQL in the native connector) and built a dashboard visualizing all three analyses together

## 📈 Key Findings

- **Funnel**: Overall conversion rate (page_view → purchase) is **1.64%**. The two biggest leaks are between `view_item` → `add_to_cart` (**79.5% drop-off**) and `begin_checkout` → `purchase` (**54.5% drop-off**) — most lost customers disappear either right after viewing a product, or right at the final purchase step.
- **RFM**: The **At Risk** segment holds the largest share of revenue — **1,478 customers (33% of purchasers) account for 41% of total revenue** ($148,444.80), despite not having purchased recently. Champions and Loyal Customers are a combined 11.6% of customers but generate 25.3% of revenue, confirming these smaller groups are disproportionately valuable.
- **Cohort**: Retention drops sharply after the first month across every cohort — **from 100% down to just 6.4% (November cohort) and 2.4% (December cohort) by month 1**, falling further to under 1% by month 2. This points to a one-and-done purchase pattern rather than a naturally repeat-purchase business.

## 💡 Recommendations

- **Fix the product-to-cart drop-off**: with 79.5% of product viewers never adding to cart, investigate product page friction — pricing clarity, image quality, reviews, or trust signals are common causes of this specific leak.
- **Reduce checkout abandonment**: the 54.5% drop between starting checkout and completing purchase suggests friction in the payment/shipping flow — simplifying this step could recover meaningful revenue with relatively low effort.
- **Prioritize win-back campaigns for the At Risk segment**: this single segment represents $148K+ in revenue from customers who are still reachable but have gone quiet — the highest-leverage retention opportunity in the data.
- **Build a real retention strategy, not just acquisition**: since natural repeat-purchase rates are very low (under 7% by month 1), relying on customers to return organically isn't working — targeted email/loyalty programs are needed to counter the one-and-done pattern seen in the cohort data.

## 📉 Dashboard

![Dashboard](images/dashboard.png)

*Dashboard built in Power BI, connected directly to BigQuery. Includes KPI summary cards, the purchase funnel, RFM segment breakdown by revenue and customer count, and a cohort retention heatmap.*

🔗 [Live Power BI dashboard link — add after publishing]

## 📁 Repository Structure

```
├── data/          raw and cleaned datasets (exported query results, if saved)
├── sql/           funnel, RFM, cohort queries (with findings documented inline)
├── notebooks/     Python cleaning & analysis (if used)
├── dashboard/     Power BI file (.pbix)
├── images/        dashboard screenshot
└── README.md
```

## 👤 Author

Sumedha · [LinkedIn](https://www.linkedin.com/in/sumedhakulkarni628/) · [GitHub](https://github.com/Sumedha628)



