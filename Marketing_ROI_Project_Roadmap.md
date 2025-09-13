# Marketing Campaign Performance & ROI Analysis — 8-Day Roadmap

This project is designed to align with Google Data Analytics Apprenticeship responsibilities:
- Assess data, identify anomalies, and document knowledge for sharing.
- Conduct custom analysis that quantifies business impact of media recommendations.
- Demonstrate understanding of the data lifecycle (collect → clean → analyze → visualize → recommend).
- Use spreadsheets + SQL; optional dashboard in Looker Studio.

## Day 1 — Setup & Data
- Option A: Download a marketing/ads CSV from Kaggle (fields: date, campaign, impressions, clicks, conversions, cost, revenue).
- Option B (fast start): Use **sample_marketing_data.csv** included in this package.
- Open the CSV in Google Sheets (File → Import) and skim for obvious issues (missing values, weird zeros).

## Day 2 — Data Cleaning
- Normalize column names to lowercase with underscores (date, campaign, impressions, clicks, conversions, cost, revenue).
- Check for nulls/negatives; fix or drop clearly invalid rows and note choices in your doc.
- (Optional) Load the CSV into SQLite/MySQL for SQL practice.

## Day 3 — Core Metrics (Sheet formulas or SQL)
- Add computed columns:
  - CTR = clicks / impressions
  - Conversion Rate (CVR) = conversions / clicks
  - CPC = cost / clicks
  - CPA = cost / conversions
  - ROAS = revenue / cost
  - ROI = (revenue - cost) / cost
- Create a pivot table by Campaign to compare metrics.

## Day 4 — Analysis (SQL or Sheets)
- Find best/worst campaigns by ROI and ROAS.
- Detect anomalies:
  - Spend without clicks (cost > 0 AND clicks = 0)
  - Extreme CPC/CPA compared to campaign average (use z-score or 1.5×IQR)
- Draft 3 insights and 2 hypotheses explaining results.

## Day 5 — Dashboard (Looker Studio or Tableau; Sheets is fine)
- Charts to include:
  1) ROI by campaign (bar)
  2) CTR & CVR trends over time (line)
  3) Revenue vs. Cost by campaign (bubble or bar)
  4) Top metrics scorecard (Impressions, Clicks, Conversions, Cost, Revenue, ROI)

## Day 6 — Recommendations
- Example: "Shift 15% budget from Campaign B → A for projected +X% ROI"
- Tie each recommendation to evidence (numbers + chart).

## Day 7 — Knowledge-Sharing Report (1–2 pages)
- Use the provided **Insight_Report_Template.md**.
- Include objective, dataset, methods, metrics definitions, findings, and recommendations.

## Day 8 — Resume & Portfolio
- Export dashboard (shareable link) and commit CSV + SQL + report to GitHub.
- Add bullets (examples in **Resume_Bullets.txt**) to your CV.