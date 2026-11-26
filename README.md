# Retail Sales Analytics Project | SQL & Power BI

## Project Overview

This project analyses retail sales data to understand business performance, product sales, customer behaviour and monthly revenue trends.

PostgreSQL is used for database management, SQL is used for data analysis, and Power BI is used to build an interactive four-page dashboard.

The project demonstrates an end-to-end data analytics workflow, from database creation and data validation to business analysis and dashboard development.

## Business Problem

The business wants to understand its sales performance and identify opportunities for improvement.

The analysis focuses on:

- Overall sales and revenue performance
- Monthly revenue trends
- Best-performing products
- Revenue contribution by category
- Customer purchasing performance
- Sales contribution by city

## Project Objectives

- Create and manage a PostgreSQL database.
- Analyse retail sales data using SQL.
- Identify revenue trends and sales patterns.
- Evaluate product and category performance.
- Analyse customer purchasing behaviour.
- Develop an interactive Power BI dashboard.
- Generate business insights and recommendations.

## Tools & Technologies

- PostgreSQL
- SQL
- Power BI Desktop
- DAX
- Git & GitHub

## Database Structure

The project uses a relational database containing information about:

- Customers
- Products
- Orders
- Order Items
- Returns

The table definitions are in `SQL/create_tables.sql`.

## SQL Analysis

SQL queries were written to answer business questions and analyse retail performance.

### Analysis Areas

**1. Sales Analysis**
- Total revenue
- Total orders
- Monthly revenue
- Overall sales performance

**2. Product Analysis**
- Revenue by product
- Units sold
- Category-wise revenue
- Top-performing products

**3. Customer Analysis**
- Top 10 customers by revenue
- Customer revenue contribution
- Customer purchasing performance
- Sales by city

**4. Data Validation**
- Checking duplicate records
- Validating table relationships
- Identifying unmatched records

### SQL Concepts Used

- SELECT, WHERE, ORDER BY
- GROUP BY and HAVING
- INNER JOIN and LEFT JOIN
- Aggregate functions
- CASE WHEN
- Subqueries
- Common Table Expressions (CTEs)
- Window functions
- Date functions

## Power BI Dashboard

An interactive four-page dashboard was developed in Power BI to visualise retail sales performance.

### 1. Sales Overview

- Total Orders, Total Units Sold, Total Revenue and Average Order Value
- Revenue by Category
- Revenue by City
- Revenue over time (by order date)
- Category and product slicers

### 2. Top Selling Products Report

- Total Units Sold and Total Revenue
- Revenue by Category
- Units Sold by Product
- Revenue by Product
- Average Price, Average Rating and Average Order Value

### 3. Customer Overview

- Total Revenue by Customer
- Total Revenue by City
- Revenue by State
- Customer table with city, state, total orders and average order value
- Total Orders, Average Order Value, Total Units Sold and Total Revenue cards

### 4. Sales Trends

- Total Revenue trend by Month
- Total Revenue vs Previous Month Revenue
- Total Orders by Month
- MoM Growth % and MoM Revenue Change
- Month slicer

## Power BI Features

- Interactive KPI cards
- DAX measures
- Data modelling
- Charts and visualisations
- Interactive slicers
- Dashboard filtering

## Project Workflow

1. Created a PostgreSQL database.
2. Created and organised database tables.
3. Imported and validated retail sales data.
4. Established relationships between tables.
5. Wrote SQL queries to answer business questions.
6. Analysed sales, products, customers and revenue.
7. Connected PostgreSQL to Power BI.
8. Created DAX measures and dashboard visuals.
9. Developed an interactive four-page dashboard.
10. Analysed the results and identified business insights.

## Key Figures

| Metric | Value |
|--------|-------|
| Total Orders | 20 |
| Total Units Sold | 114 |
| Total Revenue | 391.96K |
| Average Order Value | 19.60K |

## Key Business Insights

Insights from the SQL analysis and Power BI dashboard:

- **Top category:** Electronics generates the most revenue by a wide margin (about 300K of 391.96K), followed by Furniture, Stationery and Accessories.
- **Top product by revenue:** Laptop accounts for the largest share of revenue among all products.
- **Top products by units sold:** Notebook Pack and Pen Set sell the most units, so high volume does not always mean high revenue.
- **Top customers:** Aisha Khan is the highest-value customer, followed by Arun Kumar and Priya Nair.
- **City performance:** Mangaluru contributes about 32.6% of total revenue, followed by Kochi (18.4%) and Mysuru (16.3%). Delhi has the lowest revenue.
- **Monthly trend:** Revenue is concentrated in a few high-value orders, which makes monthly revenue uneven across January to June 2026.

## Business Recommendations

- Focus on high-performing product categories, especially Electronics.
- Optimise inventory based on product sales performance.
- Develop customer retention strategies for top-spending customers.
- Identify opportunities in cities with lower sales, such as Delhi and Jaipur.
- Monitor monthly revenue trends for better sales planning.

## Dashboard Screenshots

### Sales Overview
![Sales Overview](screenshots/sales_overview.png)

### Top Selling Products Report
![Top Selling Products](screenshots/top_selling_product.png)

### Customer Overview
![Customer Overview](screenshots/customer_overview.png)

### Sales Trends
![Sales Trends](screenshots/sales_trends.png)

## Project Folder Structure

```text
retail_sales_analytics/
│
├── documentation/
├── power_bi/
│   └── retail_sales_analytics.pbix
├── screenshots/
│   ├── customer_overview.png
│   ├── sales_overview.png
│   ├── sales_trends.png
│   └── top_selling_product.png
├── SQL/
│   ├── business question.sql
│   ├── create_tables.sql
│   └── data_analysis_queries.sql
│
└── README.md
```

## How to Run

1. Create a PostgreSQL database and run `SQL/create_tables.sql` to create the tables.
2. Import the data into the tables.
3. Run `SQL/data_analysis_queries.sql` and `SQL/business question.sql` to reproduce the analysis.
4. Open `power_bi/retail_sales_analytics.pbix` in Power BI Desktop and refresh the PostgreSQL connection if needed.

## Conclusion

This project demonstrates practical skills in PostgreSQL, SQL, data analysis, Power BI, DAX, data visualisation and business intelligence.

It shows how retail data can be organised, analysed and turned into meaningful insights through SQL queries and interactive dashboards.


```
"# retail_sales_analytics" 
