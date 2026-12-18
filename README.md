[README.md](https://github.com/user-attachments/files/36556816/README.md)
<div align="center">

# 📊 Retail Sales Analysis with SQL

**Trend, growth, segmentation and customer analysis of a bike retailer's sales, in SQL Server, reviewed with AI**

[![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](sql/)
[![AI Reviewed](https://img.shields.io/badge/AI%20Reviewed-Claude-7C3AED?style=for-the-badge)](ai/AI_code_review.md)
[![Live Dashboard](https://img.shields.io/badge/Live-Dashboard-00b894?style=for-the-badge&logo=githubpages&logoColor=white)](https://mushaf881-xi.github.io/sql-data-analytics-project/)

### 👉 [Open the interactive dashboard](https://mushaf881-xi.github.io/sql-data-analytics-project/)

</div>

---

## 📌 About the project

I analysed **60,398 sales lines, 18,484 customers and 295 products** of a bike retailer (Dec 2010 – Jan 2014) to answer six business questions in SQL:

1. **How do sales change over time?** Monthly and yearly trends
2. **How is the business growing overall?** Running totals and moving averages
3. **How does each product perform year over year?** Against its own average and its previous year
4. **Which categories drive sales?** Share of total revenue
5. **How can products and customers be grouped?** Cost ranges and VIP / Regular / New customers
6. **What does each customer look like?** A customer report view with KPIs

I built the project while following the [Data With Baraa](https://www.youtube.com/@datawithbaraa) SQL Data Analytics course, writing all six analyses in one script. I then used **AI (Claude)** to review my script, checked every suggested fix against the data, and published the results as an **interactive dashboard**.

**Tools:** SQL Server · T-SQL · SSMS · Claude (AI code review) · HTML + Chart.js · GitHub Pages

---

## 💡 Key findings

| # | Finding | Analysis |
|---|---|---|
| 1 | **2013 revenue reached 16.34M, up 180%** on 2012 (5.84M), after a 17% dip in 2012. | Change over time |
| 2 | **Average price per sales line fell from 3,193 (2011) to 310 (2013)** as cheaper accessories and clothing arrived, while customers grew from 3,255 to 17,427. | Cumulative |
| 3 | **In 2013, 62 products grew year over year and only 3 declined**; 37 products sold for the first time. | Performance (YoY) |
| 4 | **Bikes bring 96.46% of all revenue**; accessories 2.39%, clothing 1.16%. | Part-to-whole |
| 5 | **VIP customers are 9% of customers but bring 37% of revenue**, with an average order value of 2,554 vs 590 for New customers. **79% of customers are New**, a retention opportunity. | Segmentation |
| 6 | **Customers aged 30–49 bring two-thirds of revenue**, and 97% of customers bought within the last 12 months of the data. | Customer report |

*2010 (December only) and 2014 (January only) are partial years.*

---

## 🗂️ Data

A **star schema**: one fact table of sales and two dimension tables.

```mermaid
erDiagram
    dim_customers ||--o{ fact_sales : "places"
    dim_products  ||--o{ fact_sales : "appears in"
    fact_sales {
        nvarchar order_number
        int product_key FK
        int customer_key FK
        date order_date
        int sales_amount
        int quantity
        int price
    }
    dim_customers {
        int customer_key PK
        nvarchar first_name
        nvarchar last_name
        nvarchar country
        date birthdate
    }
    dim_products {
        int product_key PK
        nvarchar product_name
        nvarchar category
        int cost
    }
```

| Table | Rows | One row per |
|---|---:|---|
| `fact_sales` | 60,398 | order line |
| `dim_customers` | 18,484 | customer |
| `dim_products` | 295 | product |

The CSV files are in [`datasets/`](datasets/). They come from the Data With Baraa course.

---

## 🧮 SQL techniques used

| Analysis | Techniques |
|---|---|
| Change over time | `YEAR()`, `MONTH()`, `DATETRUNC()`, `FORMAT()`, `GROUP BY` |
| Cumulative | Window functions: `SUM() OVER (ORDER BY …)`, `AVG() OVER (…)` for running totals and moving averages |
| Performance (YoY) | CTE, `AVG() OVER (PARTITION BY …)`, `LAG()`, `CASE` labels |
| Part-to-whole | CTE, `SUM() OVER ()` for the grand total, percentage of total |
| Segmentation | `CASE` buckets, `DATEDIFF()` for customer lifespan, multi-step CTEs |
| Customer report | `CREATE VIEW`, CTE pipeline (base query → aggregation → KPIs), recency, average order value, average monthly spend |

---

## 🤖 How I used AI

I wrote the original script myself: [`sql/01_my_analysis_original.sql`](sql/01_my_analysis_original.sql).

I then asked **Claude (Anthropic)** to review it for errors and explain each one. I checked every suggested fix against the data before keeping it. The reviewed script is [`sql/02_my_analysis_ai_reviewed.sql`](sql/02_my_analysis_ai_reviewed.sql), with each change marked `-- FIX:`. The full review, with the evidence for each fix, is in [`ai/AI_code_review.md`](ai/AI_code_review.md).

**What the review caught**

| Issue in my script | Effect | Fix |
|---|---|---|
| No `GO` before `CREATE VIEW` | Script stopped with an error | Added `GO` |
| Recency measured from `GETDATE()` (today), but the data ends in Jan 2014 | Every customer looked **155+ months** inactive | Measure from the last order date in the data |
| Age measured from `GETDATE()` | **No customer under 40**; three age groups empty | Age as of the last order date |
| `total_sales / total_orders` with whole numbers | **3,637 customers** had a truncated average order value | Decimal division |
| First year of a product labelled "No change" | **130 product-years** mislabelled | Added a "First Year" label |
| Segmentation query and customer view used different filters | VIP count 1,655 in one, 1,653 in the other | Same date filter in both |

**Why AI and how I checked it:** AI review is fast at spotting errors that are easy to miss, but it can be wrong. I re-ran every query, compared before and after numbers, and only kept fixes I could explain and verify.

---

## 📁 Repository structure

```
sql-data-analytics-project/
├── sql/
│   ├── 01_my_analysis_original.sql      # my script, as I wrote it
│   └── 02_my_analysis_ai_reviewed.sql   # after AI review, changes marked -- FIX:
├── ai/
│   └── AI_code_review.md                # every issue, its fix and how I verified it
├── docs/
│   └── index.html                       # interactive dashboard (GitHub Pages)
├── datasets/
│   ├── dim_customers.csv
│   ├── dim_products.csv
│   └── fact_sales.csv
├── LICENSE
└── README.md
```

---

## 🚀 How to run

1. Install **SQL Server** (2022+ for `DATETRUNC`) and **SSMS**.
2. Create the database from the course's backup file, or import the three CSV files in [`datasets/`](datasets/) as tables named `fact_sales`, `dim_customers` and `dim_products`.
3. Open [`sql/02_my_analysis_ai_reviewed.sql`](sql/02_my_analysis_ai_reviewed.sql), change the `USE` line to your database name, and run it.

---

## 🙏 Credits

Dataset and project structure: **[Data With Baraa](https://www.youtube.com/@datawithbaraa)** SQL Data Analytics course by Baraa Khatib Salkini, released under the MIT License (see [`LICENSE`](LICENSE)). The original SQL script and the findings are my own work. The fixes in the reviewed script were suggested by Claude and verified by me (details in [`ai/AI_code_review.md`](ai/AI_code_review.md)), and the dashboard was built with AI assistance.

## 👤 Author

**Sayyed Musharraf Ali** · [GitHub @mushaf881-Xi](https://github.com/mushaf881-Xi) · [LinkedIn](https://linkedin.com/in/sayyed-musharraf-ali-)
