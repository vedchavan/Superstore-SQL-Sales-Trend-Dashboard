# 📊 Superstore Sales Trend & Seasonality Report (2014–2017)

An end-to-end **SQL + Excel** analytics project using **PostgreSQL Window Functions** (`AVG() OVER`, `LAG()`, `SUM() OVER`) to compute moving averages, YoY growth, running YTD totals, and monthly seasonality indices, visualized in an interactive Excel dashboard.

---

## 🖼️ Dashboard Preview

![Superstore Sales Dashboard](Screenshot/dashboard.png)

---

## 📌 Key Analytical Findings

* **📈 Strong 2017 Rebound:** Following a slight **-2.83%** dip in 2015, sales accelerated by **+29.47% in 2016** and **+20.36% in 2017**, reaching **$2,297,201** in total 4-year revenue.
* **🔥 Extreme Q4 Seasonality (~6x Swing):** SQL seasonality indexing proves **November (`1.84x`)**, **December (`1.70x`)**, and **September (`1.61x`)** drive peak demand, while **February (`0.31x`)** is the slowest month (**~6x lower** than November).
* **📊 Smoothed Trend Clarity:** Comparing **3-Month vs. 6-Month Moving Averages** filters out single-month volatility and confirms a consistent upward baseline trajectory from 2014 to 2017.
* **🏆 Regional & Product Leaders:** Interactive **Year**, **Segment**, and **Category** slicers break down performance across **West / East / Central / South** and the **Top 5 Sub-Categories** (`Chairs`, `Phones`, `Storage`, `Accessories`, `Tables`).

---

## 🛠️ SQL Techniques Used (`PostgreSQL`)

* **CTEs (`WITH`):** Aggregated 9,994 transactional rows into clean monthly (`DATE_TRUNC('month', order_date)`) and yearly series.
* **Moving Averages:** `AVG(total_sales) OVER (ORDER BY sales_year, sales_month ROWS BETWEEN 2 PRECEDING AND CURRENT ROW)` *(and `5 PRECEDING` for 6M)*.
* **YoY Growth:** `LAG(total_sales, 12) OVER (ORDER BY sales_month)` comparing each month to the same month in the prior year.
* **Running YTD Totals:** `SUM(total_sales) OVER (PARTITION BY sales_year ORDER BY sales_month)` resetting cleanly every January.
* **Seasonality Index:** `total_sales / AVG(total_sales) OVER ()` across calendar months 1–12.

---

## 📂 Repository Structure

```text
Superstore-SQL-Sales-Trend-Dashboard/
├── README.md
├── Superstore.xlsx                  # Interactive Excel dashboard & SQL data tabs
├── dashboard.pdf                    # Exported PDF view of the dashboard
├── SQL_Seasonality.csv              # Exported 12-month seasonality index results
├── yoy_superstore.csv               # Exported yearly YoY growth results
├── sql/
│   └── sales_analysis.sql           # PostgreSQL queries (schema, YoY, seasonality, window functions)
└── Screenshot/
    └── dashboard.png                # Dashboard preview image
```
