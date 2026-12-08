# India_Retail_Sales_Analysis_Project
End-to-end India Retail Sales Analysis capstone project using Excel, SQL, Python, and Power BI to analyze revenue, profit margins, order trends, and top cities/categories.

## Business Problem Questions & Key Insights
​Core Business Questions
​1. Overall Performance: What are total sales, total profit, order count, average order quantity, and profit margin across the dataset?
​2. Category & Sub-Category Mix: Which categories (Electronics, Furniture, Clothing, Office Supplies, Grocery) and sub-categories drive revenue versus profit margin?
​3. Regional & City Performance: Which regions (East, South, West, North) and top cities (Jaipur, Mumbai, Ahmedabad, Kolkata, Hyderabad, Bhubaneswar, etc.) generate the highest sales and best margins?
​4. Time Trends (Year & Month): How do sales and profit trend across months and years (2024 and 2025), and where are peak or dip periods?
​5. Pricing, Discounts & Fulfillment: How do Discount, Quantity, Customer Segment, and Ship Mode impact profitability?

​Key Insights from Your Project
​High-Ticket Volume Engine: Electronics dominates both revenue and profit by a wide margin compared to Furniture, Clothing, Office Supplies, and Grocery.  
​Strong Overall Margin (~10.5%): Generating roughly ₹60.77M in sales and ₹6.38M in profit across ~1,710–1,711 orders indicates high average order values—worth verifying whether any rows in retail_sales_raw.csv have unrounded floating-point artifacts or duplicate order IDs.  
​Regional Trade-Offs: East leads total sales (₹15.72M) and profit (₹1.79M) at ~11.41% margin, whereas South posts the highest order count (452 orders) and quantity (1,865) with a ~9.94% margin—pointing to opportunities to improve basket margin or discount discipline in South.  
​City Concentration: Top cities like Jaipur, Mumbai, Ahmedabad, Kolkata, Hyderabad, and Bhubaneswar contribute strong top-line sales with varying profit margins (ranging roughly from ~9.37% to ~11.58% in your SQL summary).


## 01. Excel: Raw Data, Cleaning & Dashboard
​Taking & Cleaning Raw Data in Excel
​1. Import Safely: Open the .csv via Data > From Text/CSV (UTF-8) rather than double-clicking if dates or numbers look odd.
​2. Fix Date Serials & Formats: Convert serial date numbers (such as 45292 → 2024-01-01) to proper YYYY-MM-DD dates, and extract helper columns like Year, Month, and Year-Month (TEXT(Date, "yyyy-mm")) if needed.  
​3. Clean Text & Numbers: Use TRIM() and CLEAN() to remove extra spaces, check for blanks or negative/impossible Quantity or Discount values, remove exact duplicate rows (Data > Remove Duplicates), and format currency in ₹ (#,##0.00).
​4. Standardize Table: Convert the cleaned range into an official Excel Table (Ctrl + T) so PivotTables and formulas update cleanly.
​Explaining Your Excel Dashboard (India_Retail_Sales-Dashboard)
​Your dashboard layout brings together executive KPIs, slicers, and visual breakdowns in one view:  
​Top KPI Cards: Total Sales (₹60,771,605.00), Total Profit (₹6,377,796.75), Total Orders (1711), Profit Margin % (10.50%), and Avg Order Quantity (4.03).  
​Interactive Slicers: Filter dynamically by City, Order month, and Region.  
​Charts: Monthly/yearly comparison (2024 and 2025), Sales by Sub-category horizontal bar breakdown, and SUM of sales and SUM of Profit comparison across regions.  
​Quick Polish Tip: Fix minor label typos (e.g., "Toatl Sales" → "Total Sales") and align chart axis number formatting so every visual reads cleanly at a glance.


## 02. SQL: Importing CSV/XLSX, Cleaning & Query Views
### Importing CSV / XLSX into SQL
* ** From .xlsx to .csv: Export or save your cleaned Excel sheet as CSV UTF-8 (Comma delimited) (.csv) first—SQL import wizards and LOAD DATA work most reliably with CSVs.
* ** Create Table & Import:
1. Define a staging/fact table (fact_sales or retail_sales_raw) with appropriate types (VARCHAR for IDs/text, DATE for Order_Date, INT for Quantity, DECIMAL(12,2) for monetary values).
2. Import via your SQL client's Table Data Import Wizard (e.g., MySQL Workbench) or LOAD DATA LOCAL INFILE / COPY, ensuring Order_Date is parsed into a real DATE column rather than text or a serial number.
### Cleaning & Transforming in SQL
* ** Deduplicate & Filter Nulls: Identify duplicate Order ID + product combinations using ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...) and filter out NULL keys or invalid quantities.
* ** Standardize Strings & Dates: Use TRIM(), UPPER()/INITCAP() consistency, and extract order_year, order_month, order_day, and order_year_month (DATE_FORMAT(Order_Date, '%Y-%m')).  
* ** Build Reusable Views: Create clean analytical views—such as vw_kpi_summary, vw_monthly_trend, and vw_region_summary—so reporting queries stay fast and consistent.  
### Explaining Your SQL Dashboard / Summary Outputs
Your SQL queries already act as a structured backend reporting layer:  
* ** KPI Summary (vw_kpi_summary): Aggregates total_orders (1710), total_sales (60771605), total_profit (6377796.75), and profit_margin_pct (10.49%).  
* **Category × Region Breakdown: Groups by Category and Region (SUM(Quantity), ROUND(SUM(Sales), 2), ROUND(SUM(Profit), 2)) to show Electronics leading every region, followed by Furniture and Clothing.  
Time & City Rollups: Tracks daily/monthly orders_count, total_sales, and total_profit alongside a UNION ALL executive summary covering OVERALL KPI, REGION, and TOP CITIES.


 
 
 03. Python: Importing CSV from Excel, Cleaning & Charts
Importing CSV & Cleaning in Python (pandas)
[12:29, 08/12/2026] S.V.k: import matplotlib.pyplot as plt
import pandas as pd

# 1. Import CSV exported from Excel
df = pd.read_csv("retail_sales_raw.csv")

# 2. Inspect & clean
df.columns = [c.strip() for c in df.columns]
df["Order Date"] = pd.to_datetime(df["Order Date"], errors="coerce")
df = df.drop_duplicates()

for col in ["Quantity", "Unit Price", "Discount", "Sales", "Profit"]:
  if col in df.columns:
    df[col] = pd.to_numeric(df[col], errors="coerce")

df["order_year"] = df["Order Date"].dt.year
df["order_month"] = df["Order Date"].dt.month
df["profit_margin_pct"] = (df["Profit"] / df["Sales"]) * 100
[12:30, 08/12/2026] S.V.k: Explaining Your Python Chart
​Your notebook plot (Net Sales and Profit by Category) aggregates category totals (cat_summary) and plots Net Sales vs. Profit side by side using matplotlib:  
​Electronics towers over all other categories in Net Sales (~4.5e7, i.e., ~₹45M) with a noticeable Profit bar alongside it.  
​Furniture and Clothing sit in the mid-tier, while Office Supplies and Grocery have much smaller bars on the same linear scale.  
​Improvement Tip: Because Electronics is so large, adding data labels or a secondary breakdown for non-electronics categories helps viewers spot smaller margin differences clearly



Power BI: Import, Cleaning, Schema & DAX
​Importing CSV & Cleaning in Power Query
​1. Get Data: Select Get Data > Text/CSV, choose retail_sales_raw.csv, and click Transform Data to open Power Query.
​2. Clean Steps: Promote headers, set proper data types (Date, Whole Number, Decimal Number, Text), trim whitespace (Transform > Format > Trim), replace or filter errors/nulls, and remove exact duplicates.
​3. Close & Apply: Load the cleaned table into the Power BI model.
​Data Model & Star Schema Join Process
​For a clean Star Schema in Power BI:
​Fact Table (Fact_Sales): Stores transactional measures and foreign keys (Order ID, Order Date, Region, City, Customer Segment, Category, Sub-Category, Ship Mode, Quantity, Unit Price, Discount, Sales, Profit).  
​Dimension Tables (Dim_Date, Dim_Product, Dim_Geography): Create a dedicated Dim_Date table (and mark it as a Date table) plus unique lookup tables for products and locations where needed.
​Relationships: Connect dimension primary keys (1) to Fact_Sales foreign keys () using One-to-Many (1:) relationships with Single cross-filter direction (from Dimension to Fact) so slicers filter cleanly without ambiguous loops.

​Essential DAX Functions & Measures
Total Sales = SUM(Fact_Sales[Sales])

Total Profit = SUM(Fact_Sales[Profit])

Total Orders = DISTINCTCOUNT(Fact_Sales[Order ID])

Profit Margin % = DIVIDE([Total Profit], [Total Sales], 0)

Avg Order Quantity = AVERAGE(Fact_Sales[Quantity])

Sales YoY % =
VAR CurrentSales = [Total Sales]
VAR PriorSales = CALCULATE([Total Sales], SAMEPERIODLASTYEAR(Dim_Date[Date]))
RETURN DIVIDE(CurrentSales - PriorSales, PriorSales)

SUM / AVERAGE / DISTINCTCOUNT: Core aggregations for revenue, profit, basket size, and order volume.
​DIVIDE: Safe division that avoids divide-by-zero errors in margin and growth ratios.
​CALCULATE + time intelligence (SAMEPERIODLASTYEAR / TOTALYTD): Modifies filter context for year-over-year and cumulative tracking.
​Explaining a Clear Power BI Dashboard Layout
​Header & Slicers: Title banner + slicers for Year/Month, Region, City, and Category.
​KPI Row: Cards for Total Sales, Total Profit, Profit Margin %, and Total Orders.
​Visual Grid: Line/area chart for monthly sales & profit trend, clustered/stacked bar chart for Sales & Profit by Category/Sub-Category, regional/city breakdown (bar chart or map), and a matrix table showing margins and discounts at a granular level.


# India_Retail_Sales_Analysis_Project

End-to-end *India Retail Sales Analysis* capstone project using *Excel, **SQL, **Python, and **Power BI* to analyze revenue, profit margins, order trends, and top cities/categories.

---

## Business Problem Questions & Key Insights

### Core Business Questions
1. *Overall Performance:* What are total sales, total profit, order count, average order quantity, and profit margin across the dataset?
2. *Category & Sub-Category Mix:* Which categories (Electronics, Furniture, Clothing, Office Supplies, Grocery) and sub-categories drive revenue versus profit margin?
3. *Regional & City Performance:* Which regions (East, South, West, North) and top cities (Jaipur, Mumbai, Ahmedabad, Kolkata, Hyderabad, Bhubaneswar, etc.) generate the highest sales and best margins?
4. *Time Trends (Year & Month):* How do sales and profit trend across months and years (2024 and 2025), and where are peak or dip periods?
5. *Pricing, Discounts & Fulfillment:* How do Discount, Quantity, Customer Segment, and Ship Mode impact profitability?

### Key Insights from the Project
* *High-Ticket Volume Engine:* *Electronics* dominates both revenue and profit by a wide margin compared to Furniture, Clothing, Office Supplies, and Grocery.
* *Strong Overall Margin (~10.5%):* Generating roughly *₹60.77M* (₹60,771,605) in sales and *₹6.38M* (₹6,377,796.75) in profit across *1,710–1,711 orders* indicates strong average order values.
* *Regional Trade-Offs:* *East* leads total sales (*₹15.72M) and profit (₹1.79M) at a *~11.41%* margin, whereas **South* posts the highest order count (*452 orders) and quantity (1,865) with a *~9.94%** margin—pointing to opportunities to improve basket margin or discount discipline in South.
* *City Concentration:* Top cities like *Jaipur, **Mumbai, **Ahmedabad, **Kolkata, **Hyderabad, and **Bhubaneswar* contribute strong top-line sales with profit margins ranging from *~9.37% to ~11.58%*.
*

# India_Retail_Sales_Analysis_Project

End-to-end *India Retail Sales Analysis* capstone project using *Excel, **SQL, **Python, and **Power BI* to analyze revenue, profit margins, order trends, and top cities/categories.

---

## Business Problem Questions & Key Insights

### Core Business Questions
1. *Overall Performance:* What are total sales, total profit, order count, average order quantity, and profit margin across the dataset?
2. *Category & Sub-Category Mix:* Which categories (Electronics, Furniture, Clothing, Office Supplies, Grocery) and sub-categories drive revenue versus profit margin?
3. *Regional & City Performance:* Which regions (East, South, West, North) and top cities (Jaipur, Mumbai, Ahmedabad, Kolkata, Hyderabad, Bhubaneswar, etc.) generate the highest sales and best margins?
4. *Time Trends (Year & Month):* How do sales and profit trend across months and years (2024 and 2025), and where are peak or dip periods?
5. *Pricing, Discounts & Fulfillment:* How do Discount, Quantity, Customer Segment, and Ship Mode impact profitability?

### Key Insights from the Project
* *High-Ticket Volume Engine:* *Electronics* dominates both revenue and profit by a wide margin compared to Furniture, Clothing, Office Supplies, and Grocery.
* *Strong Overall Margin (~10.5%):* Generating roughly *₹60.77M* (₹60,771,605) in sales and *₹6.38M* (₹6,377,796.75) in profit across *1,710–1,711 orders* indicates strong average order values.
* *Regional Trade-Offs:* *East* leads total sales (*₹15.72M) and profit (₹1.79M) at a *~11.41%* margin, whereas **South* posts the highest order count (*452 orders) and quantity (1,865) with a *~9.94%** margin—pointing to opportunities to improve basket margin or discount discipline in South.
* *City Concentration:* Top cities like *Jaipur, **Mumbai, **Ahmedabad, **Kolkata, **Hyderabad, and **Bhubaneswar* contribute strong top-line sales with profit margins ranging from *~9.37% to ~11.58%*.
*

## 03. Python: Importing CSV from Excel, Cleaning & Charts

### Importing CSV & Cleaning Workflow

* *Import from Excel CSV:* Loaded retail_sales_raw.csv using pandas.read_csv() after exporting cleaned data from Excel.
* *Data Cleaning:* Stripped leading/trailing column spaces, parsed Order Date into datetime, removed duplicate rows, coerced numeric fields (Quantity, Unit Price, Discount, Sales, Profit), and derived order_year, order_month, and profit_margin_pct.

### Charts & Visual Analysis

* *Category Comparison:* Aggregated net sales and profit by Category and plotted a grouped bar chart (Net Sales and Profit by Category) using matplotlib.
* *Key Takeaway:* *Electronics* leads by a wide margin over Furniture, Clothing, Office Supplies, and Grocery, making visual labels or a secondary view helpful for inspecting smaller categories.

---

## 04. Power BI: Import, Cleaning, Schema & DAX

### Import & Power Query Cleaning

* *Load & Transform:* Connected retail_sales_raw.csv via *Get Data > Text/CSV* and opened *Power Query* (Transform Data).
* *Cleaning Steps:* Promoted headers, assigned proper data types (Date, Whole Number, Decimal Number, Text), trimmed whitespace, handled nulls/errors, and removed duplicates before clicking *Close & Apply*.

### Star Schema & Relationships

* *Fact Table (Fact_Sales):* Holds transactional metrics (Quantity, Unit Price, Discount, Sales, Profit) and keys (Order ID, Order Date, Region, City, Customer Segment, Category, Sub-Category, Ship Mode).
* *Dimension Tables (Dim_Date, Dim_Product, Dim_Geography):* Separate lookup/date tables connected to Fact_Sales via **One-to-Many (1:*)* relationships with **Single* cross-filter direction.

### Key DAX Measures

```dax
Total Sales = SUM(Fact_Sales[Sales])

Total Profit = SUM(Fact_Sales[Profit])

Total Orders = DISTINCTCOUNT(Fact_Sales[Order ID])

Profit Margin % = DIVIDE([Total Profit], [Total Sales], 0)

Avg Order Quantity = AVERAGE(Fact_Sales[Quantity])

Sales YoY % =
VAR CurrentSales = [Total Sales]
VAR PriorSales = CALCULATE([Total Sales], SAMEPERIODLASTYEAR(Dim_Date[Date]))
RETURN DIVIDE(CurrentSales - PriorSales, PriorSales)


---

## 01. Excel: Raw Data, Cleaning & Dashboard

### Raw Data & Cleaning Process

* *Data Source:* Imported retail_sales_raw.csv (~1,801 lines) using *Data > From Text/CSV* so columns and delimiters load accurately.
* *Date & Number Cleanup:* Converted Excel serial dates (such as 45292 → 2024-01-01), removed extra spaces with TRIM(), verified numeric types (Quantity, Unit Price, Discount, Sales, Profit), and removed duplicate records.
* *Structured Table:* Converted the cleaned data into an Excel Table (Ctrl + T) and formatted currency values in ₹.

### Dashboard Overview (India_Retail_Sales-Dashboard)

* *KPI Cards:* Highlights *Total Sales* (₹60,771,605.00), *Total Profit* (₹6,377,796.75), *Total Orders* (1711), *Profit Margin %* (10.50%), and *Avg Order Quantity* (4.03).
* *Interactive Slicers:* Filter by City, Order month, and Region.
* *Visuals:* Tracks 2024 and 2025 trends, *Sales by Sub-category, and regional **SUM of Sales vs. SUM of Profit*.

---

## 02. SQL: Importing CSV/XLSX, Cleaning & Views

### Importing & Cleaning Workflow

* *CSV Preparation:* Exported cleaned data from Excel to .csv (UTF-8) for smooth SQL import.
* *Table & Import:* Created structured tables (fact_sales / staging table) with proper DATE, INT, and DECIMAL data types, then imported the CSV data.
* *Data Quality & Time Fields:* Filtered out invalid/null records, checked duplicates, and extracted order_year, order_month, order_day, and order_year_month.

## 02. SQL: Importing CSV/XLSX, Cleaning & Views

### Importing & Cleaning Workflow

* *CSV Preparation:* Exported cleaned data from Excel to .csv (UTF-8) for smooth SQL import.
* *Table & Import:* Created structured tables (fact_sales / staging table) with proper DATE, INT, and DECIMAL data types, then imported the CSV data.
* *Data Quality & Time Fields:* Filtered out invalid/null records, checked duplicates, and extracted order_year, order_month, order_day, and order_year_month.

### Summary Queries & Views

* *KPI & Trend Views:* Built reusable views/queries (vw_kpi_summary, vw_monthly_trend, vw_region_summary) returning ~1,710 orders, ₹60,771,605 total sales, ₹6,377,796.75 total profit, and ~10.49% profit margin.
* *Breakdowns:* Aggregated performance by Category, Region, City, and time periods (GROUP BY, ROUND(SUM(...), 2), UNION ALL executive rollups).
*
### Summary Queries & Views

* *KPI & Trend Views:* Built reusable views/queries (vw_kpi_summary, vw_monthly_trend, vw_region_summary) returning ~1,710 orders, ₹60,771,605 total sales, ₹6,377,796.75 total profit, and ~10.49% profit margin.
* *Breakdowns:* Aggregated performance by Category, Region, City, and time periods (GROUP BY, ROUND(SUM(...), 2), UNION ALL executive rollups).
*
