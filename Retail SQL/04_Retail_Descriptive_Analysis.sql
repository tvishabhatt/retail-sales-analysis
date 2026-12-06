---            1. Retail Descriptive Analysis            ---
-- All queries read from Sales_Clean / Return_Clean (made by Data_Preparation.sql):
-- product sales only, 24 full months (Dec 2009 - Nov 2011).

USE RetailAnalysis;


-- 1.Overall Sales Performance
SELECT	COUNT(*) AS Transaction_Lines,
		COUNT(DISTINCT Invoice)As Total_Invoice,
		SUM(Quantity) As Total_Quantity,
        COUNT(DISTINCT StockCode) AS Unique_Products,
        COUNT(DISTINCT Customer_ID) AS Unique_Customers,
        COUNT(DISTINCT Country) AS Countries_Served,
        SUM(Revenue) AS Gross_Revenue,
        SUM(Revenue)/COUNT(DISTINCT Invoice) AS Average_Order_Value
FROM Sales_Clean;

-- 2. Top Products by Revenue
-- (A StockCode can have more than one description, so we group by StockCode
--  and use MAX(Description) to show each product once.)
SELECT TOP 10   
        StockCode,
        MAX(Description) AS Description,
        SUM(Quantity) AS Quantity_Sold,
        Sum(Revenue) As Revenue
FROM Sales_Clean
GROUP BY StockCode
ORDER BY Revenue DESC;

-- 3.Top Products by Quantity
SELECT TOP 10  
        StockCode,
        Max(Description) AS Description,
        SUM(Quantity) AS Quantity_Sold,
        Sum(Revenue) As Revenue
FROM Sales_Clean
GROUP BY StockCode
ORDER BY Quantity_Sold DESC;

-- 4.Top Customers by Revenue
SELECT TOP 20  
        Customer_ID,
        COUNT(DISTINCT Invoice) As Orders,
        SUM(Quantity) AS Quantity,
        Sum(Revenue) As Revenue
FROM Sales_Clean
WHERE Customer_ID IS NOT NULL
GROUP BY Customer_ID
ORDER BY Revenue DESC;

-- 5.Revenue by Country
SELECT Country,
       COUNT(DISTINCT Invoice) As Orders,
       SUM(Quantity) AS Quantity,
       SUM(Revenue) AS Revenue
FROM Sales_Clean
GROUP BY Country
ORDER BY Revenue DESC;

-- 6.Revenue by Year
-- The data runs Dec 2009 - Nov 2011, so calendar years are not equal
-- (2009 = 1 month, 2011 = 11 months). We compare two full 12-month years instead.
SELECT 
     CASE WHEN InvoiceDate < '2010-12-01' THEN 'Year 1 (Dec 2009 - Nov 2010)'
         ELSE 'Year 2 (Dec 2010 - Nov 2011)' END AS Sales_Period,
    COUNT(DISTINCT Invoice) AS Orders,
    SUM(Quantity) AS Quantity,
    SUM(Revenue) AS Revenue
FROM Sales_Clean
GROUP BY CASE WHEN InvoiceDate < '2010-12-01' THEN 'Year 1 (Dec 2009 - Nov 2010)'
         ELSE 'Year 2 (Dec 2010 - Nov 2011)' END 
ORDER BY Sales_Period;

-- 7.Revenue by Month
SELECT 
    YEAR(InvoiceDate) AS Sales_Year,
    MONTH(InvoiceDate) AS Sales_Month,
    COUNT(DISTINCT Invoice) AS Orders,
    SUM(Quantity) AS Quantity,
    SUM(Revenue) AS Revenue
FROM Sales_Clean
GROUP BY YEAR(InvoiceDate),MONTH(InvoiceDate)
ORDER BY Sales_Year,Sales_Month;


-- 8.Return Summary
SELECT  COUNT(*) Total_Returns,
        COUNT(DISTINCT Invoice) AS Return_Invoices,
        SUM(Quantity) AS Returned_Quantity,
        SUM(Revenue) AS Return_Value
FROM Return_Clean;

-- 9.Net Revenue and Return Rate
-- Returns are stored as negative numbers, so ABS() makes the value positive.
-- Net Revenue = Gross Revenue - Returns.  Return Rate = Returns / Gross Revenue.
SELECT  s.Gross_Revenue,
        r.Return_Value,
        s.Gross_Revenue - r.Return_Value AS Net_Revenue,
        CAST(r.Return_Value * 100.0 / s.Gross_Revenue AS DECIMAL(5,2)) AS Return_Rate_Percent
FROM (SELECT SUM(Revenue) AS Gross_Revenue FROM Sales_Clean) s
CROSS JOIN (SELECT ABS(SUM(Revenue)) AS Return_Value FROM Return_Clean) r;
