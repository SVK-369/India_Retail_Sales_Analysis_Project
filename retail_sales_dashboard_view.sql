CREATE DATABASE IF NOT EXISTS retail_sales_db;
USE retail_sales_db;
USE retail_sales_db;
SELECT COUNT(*) AS total_rows FROM fact_sales;
SELECT * FROM fact_sales LIMIT 10;
UPDATE fact_sales
SET Profit = REPLACE(Profit, ',', '')
WHERE Profit IS NOT NULL;


ALTER TABLE fact_sales MODIFY COLUMN Profit DECIMAL(12, 2);
UPDATE fact_sales
SET Order_Date = STR_TO_DATE(Order_Date, '%m-%d-%y')
WHERE Order_Date IS NOT NULL;

ALTER TABLE fact_sales MODIFY COLUMN Order_Date DATE;
SELECT COUNT(*) AS total_rows FROM fact_sales;
SELECT * FROM fact_sales LIMIT 5;
SHOW COLUMNS FROM fact_sales;
SET SQL_SAFE_UPDATES = 0;

UPDATE fact_sales
SET Order_Date = STR_TO_DATE(Order_Date, '%m-%d-%y')
WHERE Order_Date IS NOT NULL;
ALTER TABLE fact_sales MODIFY COLUMN Order_Date DATE;

SELECT COUNT(*) AS total_rows, MIN(Order_Date) AS min_date, MAX(Order_Date) AS max_date
FROM fact_sales;
SET SQL_SAFE_UPDATES = 0;

UPDATE fact_sales
SET `Order Date` = STR_TO_DATE(`Order_Date`, '%m-%d-%y')
WHERE `Order Date`IS NOT NULL;

ALTER TABLE fact_sales MODIFY COLUMN `Order Date` DATE;

SELECT COUNT(*) AS total_rows, MIN('Order Date') AS min_date, MAX('Order Date') AS max_date
FROM fact_sales;
SELECT DISTINCT `Order Date`
FROM fact_sales
LIMIT 15;
SELECT `Order Date`
FROM fact_sales
WHERE `Order Date` IS NOT NULL
  AND STR_TO_DATE(`Order Date`, '%m-%d-%y') IS NULL
LIMIT 10;

SELECT COUNT(*) AS total_rows, MIN(`Order Date`) AS min_date, MAX(`Order Date`) AS max_date
FROM fact_sales;

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME = 'fact_sales';
SET SQL_SAFE_UPDATES = 0;

UPDATE fact_sales
SET `Order _Date` = STR_TO_DATE(`Order _Date`, '%m-%d-%y')
WHERE `Order _Date` IS NOT NULL;

ALTER TABLE fact_sales MODIFY COLUMN `Order _Date` DATE;

SELECT COUNT(*) AS total_rows, MIN(`Order _Date`) AS min_date, MAX(`Order _Date`) AS max_date
FROM fact_sales;
ALTER TABLE fact_sales RENAME COLUMN `Order _Date` TO Order_Date;

DESCRIBE fact_sales;
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT `Order ID`) AS unique_orders,
  SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS null_dates,
  SUM(CASE WHEN sales IS NULL THEN 1 ELSE 0 END) AS null_sales,
  SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END) AS null_profit
FROM fact_sales;
SELECT *
FROM fact_sales
LIMIT 5;
SELECT Order_Date
FROM fact_sales
LIMIT 5;
SELECT
    YEAR(Order_Date) AS sales_year,
    MONTH(Order_Date) AS sales_month
FROM fact_sales
LIMIT 5;
SELECT
    YEAR(Order_Date) AS sales_year,
    MONTH(Order_Date) AS sales_month,
    COUNT(*) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM fact_sales
GROUP BY
    YEAR(Order_Date),
    MONTH(Order_Date)
ORDER BY
    sales_year,
    sales_month;
    SELECT
  Category,
  Region,
  SUM(Quantity) AS total_qty,
  ROUND(SUM(sales), 2) AS total_sales,
  ROUND(SUM(Profit), 2) AS total_profit
FROM fact_sales
GROUP BY Category, Region
ORDER BY total_sales DESC;
SELECT
    Region,
    COUNT(*) AS total_orders,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM fact_sales
GROUP BY Region
ORDER BY total_sales DESC;

SELECT
    `Customer Segment`,
    COUNT(*) AS total_orders,
    SUM(Quantity) AS total_quantity,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM fact_sales
GROUP BY `Customer Segment`
ORDER BY total_sales DESC;


SELECT DATE_FORMAT(Order_Date, '%Y-%m') AS order_year_month
FROM fact_sales;

SELECT
    DATE_FORMAT(Order_Date, '%Y-%m') AS order_year_month,
    COUNT(*) AS orders_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM fact_sales
GROUP BY DATE_FORMAT(Order_Date, '%Y-%m')
ORDER BY order_year_month;
SELECT
    Order_Date,
    COUNT(*) AS orders_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM fact_sales
GROUP BY Order_Date
ORDER BY Order_Date;

SELECT
    Order_Date,
    DATE_FORMAT(Order_Date, '%Y-%m') AS order_year_month,
    YEAR(Order_Date) AS order_year,
    MONTH(Order_Date) AS order_month,
    DAY(Order_Date) AS order_day,
    Region,
    City,
    COUNT(*) AS orders_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM fact_sales
GROUP BY
    Order_Date,
    DATE_FORMAT(Order_Date, '%Y-%m'),
    YEAR(Order_Date),
    MONTH(Order_Date),
    DAY(Order_Date),
    Region,
    City
ORDER BY
    Order_Date,
    Region,
    City;
  
    
  -- Panel 1: Overall KPI Summary
CREATE OR REPLACE VIEW vw_kpi_summary AS
SELECT
    COUNT(*) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_pct
FROM fact_sales;

-- Panel 2: Monthly Sales & Profit Trend with Visual Bar
CREATE OR REPLACE VIEW vw_monthly_trend AS
SELECT
    DATE_FORMAT(Order_Date, '%Y-%m') AS order_year_month,
    COUNT(*) AS orders_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    REPEAT('█', GREATEST(1, ROUND(SUM(sales) / 300000))) AS sales_chart
FROM fact_sales
GROUP BY DATE_FORMAT(Order_Date, '%Y-%m')
ORDER BY order_year_month;

-- Panel 3: Regional Performance
CREATE OR REPLACE VIEW vw_region_summary AS
SELECT
    Region,
    COUNT(*) AS orders_count,
    ROUND(SUM(sales), 2) AS total_sales,
    
    

    ROUND(SUM(profit), 2) AS total_profit
FROM fact_sales
GROUP BY Region
ORDER BY total_sales DESC;  
    
    
    SELECT * FROM vw_kpi_summary;
    CREATE OR REPLACE VIEW vw_all_in_one_dashboard AS

-- 1. OVERALL KPI SUMMARY
SELECT 
    '1. OVERALL KPI' AS section,
    'All Data' AS category_name,
    COUNT(*) AS orders_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    CONCAT(ROUND((SUM(profit) / SUM(sales)) * 100, 2), '%') AS profit_margin
FROM fact_sales

UNION ALL

-- 2. REGION SUMMARY
SELECT 
    '2. REGION' AS section,
    Region AS category_name,
    COUNT(*) AS orders_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    CONCAT(ROUND((SUM(profit) / SUM(sales)) * 100, 2), '%') AS profit_margin
FROM fact_sales
GROUP BY Region

UNION ALL

-- 3. TOP 10 CITIES BY SALES
(SELECT 
    '3. TOP CITIES' AS section,
    City AS category_name,
    COUNT(*) AS orders_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    CONCAT(ROUND((SUM(profit) / SUM(sales)) * 100, 2), '%') AS profit_margin
FROM fact_sales
GROUP BY City
ORDER BY total_sales DESC
LIMIT 10)

UNION ALL

-- 4. MONTHLY TREND (ALL MONTHS & YEARS)
(SELECT 
    '4. MONTHLY TREND' AS section,
    DATE_FORMAT(Order_Date, '%Y-%m') AS category_name,
    COUNT(*) AS orders_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    CONCAT(ROUND((SUM(profit) / SUM(sales)) * 100, 2), '%') AS profit_margin
FROM fact_sales
GROUP BY DATE_FORMAT(Order_Date, '%Y-%m')
ORDER BY category_name);
SELECT * FROM vw_all_in_one_dashboard;