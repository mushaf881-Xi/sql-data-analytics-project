[README.md](https://github.com/user-attachments/files/36559095/README.md)
<div align="center">

# 📊 Retail Sales Analysis with SQL

**Trend, growth, segmentation and customer analysis of a bike retailer's sales, in SQL Server**

[![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](sql/sales_analysis.sql)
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

All six analyses are in one script: [`sql/sales_analysis.sql`](sql/sales_analysis.sql). The results are published as an **[interactive dashboard](https://mushaf881-xi.github.io/sql-data-analytics-project/)**.

**Tools:** SQL Server · T-SQL · SSMS · HTML + Chart.js (dashboard) · GitHub Pages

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

### Recommendations

- **Retain the VIPs.** 1,653 customers bring 37% of revenue, so a loyalty programme for this group protects the largest share of sales.
- **Turn New customers into repeat buyers.** 14,629 customers (79%) have under 12 months of history; a second-purchase campaign is the biggest growth lever.
- **Use accessories to drive bike sales.** Accessories and clothing pulled in thousands of new customers in 2013, but bikes still earn 96% of revenue. Bundling the two can lift order value.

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

The CSV files are in [`datasets/`](datasets/).

---

## 🧮 SQL techniques used

| Analysis | Techniques |
|---|---|
| Change over time | `YEAR()`, `MONTH()`, `DATETRUNC()`, `FORMAT()`, `GROUP BY` |
| Cumulative | Window functions: `SUM() OVER (ORDER BY …)` for running totals, `AVG() OVER (…)` for moving averages |
| Performance (YoY) | CTE, `AVG() OVER (PARTITION BY …)`, `LAG()`, `CASE` labels |
| Part-to-whole | CTE, `SUM() OVER ()` for the grand total, percentage of total |
| Segmentation | `CASE` buckets, `DATEDIFF()` for customer lifespan, multi-step CTEs |
| Customer report | `CREATE VIEW`, CTE pipeline (base query → aggregation → KPIs), recency, average order value, average monthly spend |

**A detail worth noting:** the data ends on 28 Jan 2014, so recency and age are measured from the last order date in the data, not from today's date. Using `GETDATE()` would make every customer look more than 12 years inactive.

---

## 📁 Repository structure

```
sql-data-analytics-project/
├── sql/
│   └── sales_analysis.sql      # all six analyses + the customer report view
├── docs/
│   └── index.html              # interactive dashboard (GitHub Pages)
├── datasets/
│   ├── gold.dim_customers.csv
│   ├── gold.dim_products.csv
│   └── gold.fact_sales.csv
├── LICENSE
└── README.md
```

---

## 🚀 How to run

1. Install **SQL Server** (2022 or later for `DATETRUNC`) and **SSMS**.
2. Create a database and import the three CSV files in [`datasets/`](datasets/) as tables named `fact_sales`, `dim_customers` and `dim_products`.
3. Open [`sql/sales_analysis.sql`](sql/sales_analysis.sql), change the `USE` line to your database name, and run it.

---

## 🙏 Credits

The dataset and the project idea come from the **[Data With Baraa](https://www.youtube.com/@datawithbaraa)** 

## 👤 Author

**Sayyed Musharraf Ali** · [GitHub @mushaf881-Xi](https://github.com/mushaf881-Xi) · [LinkedIn](https://linkedin.com/in/sayyed-musharraf-ali-)
