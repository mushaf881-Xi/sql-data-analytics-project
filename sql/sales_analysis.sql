/*
===============================================================================
Change Over Time Analysis
===============================================================================
Purpose:
    - To track trends, growth, and changes in key metrics over time.
    - For time-series analysis and identifying seasonality.
    - To measure growth or decline over specific periods.
*/

use Datawarehouseanalytics2
select YEAR(order_date) AS order_year,
MONTH(order_date) AS order_yearr,
SUM(sales_amount) as total_sales , 
count(DISTINCT customer_key) AS total_customers from fact_sales
where order_date IS NOT  NULL 
group by YEAR(order_date) , MONTH(order_date) 
order by YEAR(order_date),MONTH(order_date);

---#or  

select DATETRUNC(month ,order_date) AS order_date,
SUM(sales_amount) as total_sales , 
count(DISTINCT customer_key) AS total_customers from fact_sales
where order_date IS NOT  NULL 
group by DATETRUNC(month ,order_date)  
order by DATETRUNC(month ,order_date);

---or

select FORMAT(order_date , 'yyyy-MMM') AS order_date,
SUM(sales_amount) as total_sales , 
count(DISTINCT customer_key) AS total_customers from fact_sales
where order_date IS NOT  NULL 
GROUP BY YEAR(order_date), MONTH(order_date)
ORDER BY YEAR(order_date), MONTH(order_date);



/*
===============================================================================
Cumulative Analysis
===============================================================================
Purpose:
    - To calculate running totals or moving averages for key metrics.
    - To track performance over time cumulatively.
    - Useful for growth analysis or identifying long-term trends.

===============================================================================
*/

--- Calculate the total sales per month 
--- running total of sales over time

SELECT order_date ,total_sales , SUM(total_sales) over (order by order_date) from
(
 select DATETRUNC(month , order_date) AS order_date , 
 SUM(sales_amount) AS total_sales
 from fact_sales
 where order_date IS NOT NULL
 group by DATETRUNC(month , order_date)
 )t

 --- Calculate the total sales per year 
--- running total of sales over time

SELECT order_date ,total_sales , 
SUM(total_sales) over (order by order_date) as running_total ,
AVG(average_price) over (order by order_date) as average_price
from
(
 select DATETRUNC(year , order_date) AS order_date , 
 SUM(sales_amount) AS total_sales,
 AVG(price) as average_price
 from fact_sales
 where order_date IS NOT NULL
 group by DATETRUNC(year , order_date)
 )t



 /*
===============================================================================
Performance Analysis (Year-over-Year, Month-over-Month)
===============================================================================
Purpose:
    - To measure the performance of products, customers, or regions over time.
    - For benchmarking and identifying high-performing entities.
    - To track yearly trends and growth.

===============================================================================

 analyz the performance of products by comparing thier sales to both the average sales perfromance of the product and the 
 previous years sales*/

with yearly_product_sale as( select 
 YEAR(f.order_date) AS order_year,
 SUM(f.sales_amount) AS current_sales,
 p.product_name
 from fact_sales f
 left join 
 dim_products p
 on f.product_key = p.product_key
 where order_date IS NOT NULL
 group by  YEAR(f.order_date), p.product_name
 )

 select 
 order_year , 
 product_name , 
 current_sales,
 AVG(current_sales) over (PARTITION BY product_name) as average_sales,
 current_sales - AVG(current_sales) over (PARTITION BY product_name) as diff_avg,
 CASE 
 WHEN current_sales - AVG(current_sales) over (PARTITION BY product_name) >0 THEN 'Above Average'
 WHEN current_sales - AVG(current_sales) over (PARTITION BY product_name) <0 THEN 'Below Average'
 ELSE 'Avg'
 END Avg_change,

 -- YEAR OVER YEAR ANALYSIS
 LAG(current_sales) over(PARTITION BY product_name order by order_year ) as py_sales,
 current_sales -  LAG(current_sales) over(PARTITION BY product_name order by order_year ) as diff_py,
 CASE 
 WHEN  current_sales -  LAG(current_sales) over(PARTITION BY product_name order by order_year )>0 THEN 'Increase'
 WHEN  current_sales -  LAG(current_sales) over(PARTITION BY product_name order by order_year )<0 THEN 'Decrease'
 ELSE 'No change'
 END py_change


 from yearly_product_sale
 order by product_name ,order_year


 --- WHICH CATEGORIES CONTRIBUTE THE MOST TO OVERRAL SALES 

 
with cte1 as  
 (
 select category , SUM(sales_amount) as total_sales
 from fact_Sales f LEFT JOIN 
 dim_products p on
 f.product_key = p.product_key
 GROUP BY category 
 )

select category , total_sales , sum(total_sales) over () AS overall_sales , 
CONCAT(ROUND((CAST(total_sales as float) / sum(total_sales) over ())*100,2),'%') as percentage_of_total
from cte1
order by total_sales desc;


/*
===============================================================================
Data Segmentation Analysis
===============================================================================
Purpose:
    - To group data into meaningful categories for targeted insights.
    - For customer segmentation, product categorization, or regional analysis.
===============================================================================
*/

--- Segmentaion products into cost ranges and count how many products fall into each segment 

WITH cte1 as (select product_name , cost ,
CASE 
WHEN cost<100 THEN 'Below 100'
WHEN cost between 100 AND 500 THEN '100 - 500'
WHEN cost between 501 AND 1000 THEN'501 - 1000'
ELSE 'Above 1000'
END cost_range 
from dim_products)

select count(product_name) as total_range ,cost_range from cte1
group by cost_range
order by total_range desc;

/*Group customers into three segments based on their spending behaviour :
  -VIP : Customers with at least 12 months of history and spending more than 5000
  - Regular : Customers with at least 12 months of history and spending less than 5000
  - Customers with lifespan less than 12  
  and find the total number of customers by each group*/


WITH cte1 as (
SELECT
c.customer_key,
SUM(f.sales_amount) as total_spending,
MIN(order_date) AS FIRST_ORDER,
MAX(order_date) AS LAST_ORDER,
DATEDIFF(month,MIN(order_date),MAX(order_date) ) as lifespan
from fact_sales f 
LEFT JOIN
dim_customers c ON
f.customer_key = c.customer_key
group by c.customer_key 
),

cte2 as (
select customer_key , 
CASE 
WHEN lifespan >= 12  AND  total_spending > 5000 THEN 'VIP'
WHEN lifespan >= 12  AND total_spending <= 5000 THEN 'Regualar'
ELSE 'New'
END customer_segment
from cte1)

select customer_segment,COUNT(customer_key) as total_customer  from cte2
group by customer_segment
order by total_customer desc; 


/*
================================================================================================================================
CUSTOMER REPORT
================================================================================================================================
Purpose :
- This report consolidates key customers metrics and behaviours 

Highlight :
 1. Gather essential fields such as names , ages and transaction details 
 2. Segments customers into categories (VIP , REGULAR , NEW ) and age groups.
 3. Aggregates customers - level metrics :
   - total orders
   - total sales
   - total quantity purchased
   - lifespan (in months)

 4. Calculates valuable KPIs :
    - recency (months since last orders)
    - average order value
    - average monhtly spend

===========================================================================================================

*/


CREATE VIEW report_customers AS

with  base_query as (
/*------------------------------------------------------------------------------------------
1) base query : retrieve core columns from tables
--------------------------------------------------------------------------------------------*/
select 
f.product_key,
f.order_date,
f.order_number,
f.sales_amount,
f.quantity,
c.customer_key,
c.customer_number,
c.birthdate,
DATEDIFF(year , c.birthdate , GETDATE()) as age,
CONCAT(c.first_name , ' ' , c.last_name) AS CUSTOMER_NAME
from fact_sales f
left join 
dim_customers c
on c.customer_key = f.customer_key
where f.order_date IS NOT NULL ),


customer_aggregation as (
/*2) customer aggregation : summarize key metrics at the customer level
---------------------------------------------------------------------------------------------*/

select 
customer_key,
customer_number,
customer_name , 
age,
COUNT(DISTINCT order_number) as total_orders,
SUM(sales_amount) as total_sales , 
SUM(quantity) as total_quantity,
MAX(order_date) AS as_of_date ,
COUNT(DISTINCT product_key) as total_products,
MAX(order_date) as last_order_date,
DATEDIFF(month , min(order_date) , max(order_date)) as lifespan
from  base_query

group by customer_key ,
customer_name ,
customer_number , 
age)

select 
customer_key,
customer_number,
customer_name , 
age,
CASE
WHEN lifespan >= 12  AND  total_sales > 5000 THEN 'VIP'
WHEN lifespan >= 12  AND total_sales <= 5000 THEN 'Regualar'
ELSE 'New'
END customer_segment,
CASE 
WHEN age< 20 THEN 'under 20'
WHEN age between 20 AND 29 THEN '20-29'
WHEN age between 30 AND 39 THEN '30-39'
WHEN age between 40 AND 49 THEN '40-49'
ELSE '50 and above'
END age_group,

total_orders,
total_sales , 
total_quantity,
total_products,
last_order_date,
DATEDIFF(month , last_order_date , GETDATE()) as recency,
lifespan,

--- Compute Average order value (AOV)
CASE 
WHEN total_orders = 0 THEN 0
ELSE total_sales / total_orders
END avg_order_value,

--- Compute Average montly spend 
CASE 
WHEN lifespan = 0 THEN total_sales
ELSE total_sales / lifespan
END avg_monthly_spend
from  customer_aggregation
Go


select * from report_customers


