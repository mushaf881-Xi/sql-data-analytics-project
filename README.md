<div align="center">

# 📊 SQL Data Analytics Project

**Exploratory & advanced sales analytics on a retail data warehouse, written in T-SQL**

[![SQL Server](https://img.shields.io/badge/SQL%20Server-2017%2B-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](#-getting-started)
[![T-SQL](https://img.shields.io/badge/T--SQL-14%20scripts-0078D4?style=for-the-badge)](scripts/)
[![Live Dashboard](https://img.shields.io/badge/Live-Dashboard-00b894?style=for-the-badge&logo=githubpages&logoColor=white)](https://mushaf881-xi.github.io/sql-data-analytics-project/)
[![License: MIT](https://img.shields.io/badge/License-MIT-f2a600?style=for-the-badge)](LICENSE)

### 👉 [Open the interactive dashboard](https://mushaf881-xi.github.io/sql-data-analytics-project/)

</div>

---

## 📌 Overview

This project answers real business questions about a bike retailer — **29.4M in revenue, 27,659 orders, 18,484 customers and 295 products** sold between **Dec 2010 and Jan 2014** — using nothing but SQL.

It moves step by step from *"what's in this database?"* to *"who are our VIP customers and which products are dead weight?"*, and finishes with two reusable **reporting views** that a BI tool (Power BI, Tableau, Excel) can plug straight into.

**Skills demonstrated**

| Area | Techniques |
|---|---|
| Data loading | `BULK INSERT`, staging tables, `TRY_CONVERT`, data-type hardening, indexes |
| Aggregation | `GROUP BY`, `COUNT(DISTINCT)`, `SUM`, `AVG`, `UNION ALL` reports |
| Window functions | `RANK`, `DENSE_RANK`, `ROW_NUMBER`, `LAG`, `NTILE`, `SUM() OVER`, running totals, moving averages |
| Time intelligence | `DATETRUNC`, `DATEFROMPARTS`, YoY, YTD, seasonality |
| Segmentation | `CASE` logic, RFM-style customer segments, cost bands, Pareto analysis |
| Reporting | CTE pipelines packaged as `CREATE OR ALTER VIEW` |

---

## 🗂️ Data Model

A classic **star schema** in the `gold` layer of a data warehouse:

```mermaid
erDiagram
    dim_customers ||--o{ fact_sales : "places"
    dim_products  ||--o{ fact_sales : "appears in"

    dim_customers {
        int customer_key PK
        nvarchar customer_number
        nvarchar first_name
        nvarchar last_name
        nvarchar country
        nvarchar gender
        date birthdate
    }
    dim_products {
        int product_key PK
        nvarchar product_name
        nvarchar category
        nvarchar subcategory
        int cost
        nvarchar product_line
    }
    fact_sales {
        nvarchar order_number
        int product_key FK
        int customer_key FK
        date order_date
        int sales_amount
        smallint quantity
        int price
    }
```

| Table | Rows | Grain |
|---|---:|---|
| `fact_sales` | 60,398 | one row per order line |
| `dim_customers` | 18,484 | one row per customer |
| `dim_products` | 295 | one row per product |

---

## 🧭 Analysis Roadmap

| # | Script | Question it answers |
|---|---|---|
| 00 | [`init_database`](scripts/00_init_database.sql) | Build the database, schema and tables, then load the CSVs safely |
| 01 | [`database_exploration`](scripts/01_database_exploration.sql) | What tables and columns exist, and how big are they? |
| 02 | [`dimensions_exploration`](scripts/02_dimensions_exploration.sql) | Which countries, categories and products are in the data? |
| 03 | [`date_range_exploration`](scripts/03_date_range_exploration.sql) | What period does the data cover? How old are customers? |
| 04 | [`measures_exploration`](scripts/04_measures_exploration.sql) | What are the headline KPIs of the business? |
| 05 | [`magnitude_analysis`](scripts/05_magnitude_analysis.sql) | How are customers, products and revenue distributed? |
| 06 | [`ranking_analysis`](scripts/06_ranking_analysis.sql) | Who / what are the best and worst performers? |
| 07 | [`change_over_time_analysis`](scripts/07_change_over_time_analysis.sql) | How do sales trend by month and year? Any seasonality? |
| 08 | [`cumulative_analysis`](scripts/08_cumulative_analysis.sql) | Running totals, YTD and moving averages |
| 09 | [`performance_analysis`](scripts/09_performance_analysis.sql) | How does each product perform vs. its average and last year? |
| 10 | [`data_segmentation`](scripts/10_data_segmentation.sql) | Which customers are VIP / Regular / New? Product cost bands? |
| 11 | [`part_to_whole_analysis`](scripts/11_part_to_whole_analysis.sql) | Which categories and countries drive revenue? How concentrated is it? |
| 12 | [`report_customers`](scripts/12_report_customers.sql) | 📄 View: one row per customer with KPIs and segments |


---

## 💡 Key Findings

> All numbers below come straight from the scripts. Explore them interactively in the **[dashboard](https://mushaf881-xi.github.io/sql-data-analytics-project/)**.

### 1. Bikes pay the bills, accessories bring the traffic
- **Bikes = 96.5% of revenue** but only **25% of units sold**.
- **Accessories = 60% of units** but only **2.4% of revenue** — yet they have the **best gross margin (62.8%)** vs. 39.2% for bikes.

### 2. 2013 was a breakout year — driven by a new product mix
| Year | Revenue | Customers | Avg price per line |
|---|---:|---:|---:|
| 2011 | 7.08M | 2,216 | 3,193 |
| 2012 | 5.84M (−17%) | 3,255 | 1,720 |
| 2013 | **16.34M (+180%)** | **17,427** | 310 |

Accessories and clothing were only sold from 2013 onward. Low-price add-ons pulled in a wave of new customers, while bike sales also more than doubled. *(Dec-2010 and Jan-2014 are partial months.)*

### 3. Revenue is highly concentrated
- The **top 20% of customers generate 66%** of revenue; the bottom 40% generate barely **1%**.
- **VIP customers** (12+ months of history, > 5,000 spend) are **9% of customers but 37% of revenue**.
- **79% of customers are "New"** (less than 12 months of history), a retention opportunity.

### 4. Australia punches far above its weight
Australia's revenue (**9.06M**) is almost the same as the US (**9.16M**) with **less than half the buyers**: **2,523 per Australian buyer vs. 1,225 per US buyer**.

### 5. More than half the catalogue never sold
**165 of 295 products (56%) have zero sales**, including **all 127 Components** (frames, wheels, parts). 66 "High-Performer" products produce **94%** of revenue.

### 6. Who buys
Customers aged **30–49 generate two-thirds** of revenue. The Mountain-200 and Road-150 bike families fill the entire top 10 products.

---

## 🛠️ Improvements Over the Original Scripts

Every script was reviewed and checked against the data. Real bugs that were fixed:

| Script | Issue | Fix |
|---|---|---|
| `00` | CSV path pointed to `csv-files` (folder is `flat-files`); dates are `DD-MM-YYYY`, which `BULK INSERT` misreads on a US-English server | Text staging tables → `TRY_CONVERT(date, …, 105)`; empty strings → `NULL`; one `@project_path` variable; primary keys, indexes and a row-count check |
| `12` | Missing comma in `total_products lifespan` silently renamed `total_products` to `lifespan` and dropped the real lifespan | Comma restored, both columns returned |
| `12` | Integer division in AOV and monthly spend; recency measured from `GETDATE()` (≈ 12 years for everyone) | Decimal math, `NULLIF` guards, recency and age measured from the last order date |
| `07` | `ORDER BY FORMAT(order_date, 'yyyy-MMM')` sorts months alphabetically (Apr, Aug, Dec …) | Group and sort by the real month; format only the label |
| `10` | Overlapping `BETWEEN` cost bands (500 fits two bands) | Half-open bands `[0,100) [100,500) [500,1000) [1000,∞)` |

### 🤖 How AI was used

**My own work** ([`my_queries/`](my_queries/)): I wrote the change-over-time, cumulative, year-over-year performance, part-to-whole, segmentation and customer-report queries myself, as one script, following the course structure.

**AI-assisted** (Claude, by Anthropic): I then used Claude as a code reviewer. It flagged real logic errors in queries like mine, such as months sorting alphabetically, integer division in AOV, recency measured from today instead of the data's end date, overlapping `BETWEEN` ranges and a MySQL-style comment that breaks SQL Server. The full, corrected script set in [`scripts/`](scripts/) (the course scripts, revised), the extra analyses (customer Pareto, country comparison, the product report view) and the dashboard page were built with Claude's help. I checked the results against the data, and all numbers in this README come from the SQL output.

Other improvements: exact age calculation, `AVG()` on decimals instead of truncated integers, ties handled with `RANK()` instead of `TOP`, explicit `ROWS` window frames, YoY %, "First Year" label instead of a misleading "No Change", Pareto / country / per-category rankings, and a **new product report view** (`13_report_products.sql`).

---

## 🚀 Getting Started

**Requirements:** SQL Server 2017+ (2022+ for the optional `DATETRUNC` query) and SSMS or Azure Data Studio.

```bash
git clone https://github.com/mushaf881-Xi/sql-data-analytics-project.git
```

1. Open `scripts/00_init_database.sql` and set `@project_path` to your clone folder, e.g.
   ```sql
   DECLARE @project_path NVARCHAR(400) = N'C:\sql\sql-data-analytics-project';
   ```
2. Run it. The final query should report **18,484 / 295 / 60,398** rows.
   *(Alternatively, restore `datasets/DataWarehouseAnalytics.bak`.)*
3. Run scripts `01` → `13` in order. Scripts `12` and `13` create the views:
   ```sql
   SELECT TOP 10 * FROM report_customers ORDER BY total_sales DESC;
   SELECT * FROM report_products WHERE product_segment = 'Never Sold';
   ```

> ⚠️ `00_init_database.sql` drops and recreates the `DataWarehouseAnalytics` database.

---

## 📁 Repository Structure

```
sql-data-analytics-project/
├── datasets/
│   ├── DataWarehouseAnalytics.bak     # SQL Server backup (ready-made database)
│   └── flat-files/                    # CSV source data
│       ├── gold.dim_customers.csv
│       ├── gold.dim_products.csv
│       └── gold.fact_sales.csv
├── docs/
│   ├── index.html                     # Interactive dashboard (GitHub Pages)
│   ├── Project Roadmap.pdf
│   ├── Project Roadmap.png
│   └── Project_Notes_Sketches.pdf
├── my_queries/                        # My own first-pass queries (before the AI review)
├── scripts/                           # 00 → 13 analysis scripts
├── LICENSE
└── README.md
```

---

## 🙏 Credits

The dataset and the original script structure come from the **[Data With Baraa](https://www.youtube.com/@datawithbaraa)

## 🛡️ License

Released under the [MIT License](LICENSE).

## 👤 Author

**GitHub:** [@mushaf881-Xi](https://github.com/mushaf881-Xi)

If this project helped you, consider giving it a ⭐
