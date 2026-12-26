# How much do repeat customers spend?

In 2023, **119 of 162 customers** placed at least two orders. They accounted for **92.88% of sales**. The dashboard shows why a second purchase is a useful point to test a retention campaign.

![Buyer and sales shares by frequency and monthly sales. The 44 customers ordering six or more times generated 54.19% of sales.](Overview.svg)

[Download interactive dashboard](https://github.com/Fuqqu1711/Ecommerce-Customer-Retention/raw/refs/heads/main/Dashboard.html) · [Power BI file](Customer%20Retention.pbix) · [SQL analysis](analysis/metrics.sql)

Open the downloaded HTML file in a browser to explore the results by half-year, switch between charts and tables, or export a CSV. The dashboard runs offline and contains only aggregate figures.

## Who generates sales?

| Orders per buyer | Buyers | Share of buyers | Share of sales |
|---|---:|---:|---:|
| 1 | 43 | 26.54% | 7.12% |
| 2–3 | 45 | 27.78% | 16.84% |
| 4–5 | 30 | 18.52% | 21.84% |
| 6 or more | 44 | 27.16% | 54.19% |

The 44 highest-frequency buyers generated more than half of sales. A separate group of 43 people bought only once. Test a follow-up for first-time buyers and compare their second-purchase rate with a holdout group after 60 days.

## Method

The Orders sheet contains **636 transaction rows**, 635 distinct order IDs and 162 buyers. One order ID occurs under two customers. Counting distinct orders within each customer keeps both purchases. The sales total is ₹1,710,983.12.

The interactive view recalculates frequency for the selected period. A repeat buyer placed at least two orders in that window. Measuring retention would require tracking a defined cohort into a later period. The original Power BI report also explores recency, frequency and monetary value (RFM).

## Reproduce the headline figures

The check reads the Orders sheet in the order workbook and groups purchases by customer. The [Python script](analysis/check.py) loads selected fields into a temporary SQLite database in memory. Run it from the repository root with Python 3.10 or later.

~~~sh
python -m pip install openpyxl
python analysis/check.py
~~~

## Power BI design

The [report theme](ReportTheme.json) uses the palette and type sizes of the portfolio view. In Power BI Desktop, import it through **View → Themes → Browse for themes**. It sets styling defaults. The interactive HTML view is a separate layout, and the original Power BI file is preserved.

---

**Furqaan Panwala** · [Analytics portfolio](https://github.com/Fuqqu1711/Business-Anomaly-Revenue-Leakage-Dashboard/blob/main/PORTFOLIO.md) · [GitHub](https://github.com/Fuqqu1711)
