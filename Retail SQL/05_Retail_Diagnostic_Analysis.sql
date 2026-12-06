---			2.Retail Diagnostic Analysis			---
-- All queries read from Sales_Clean / Return_Clean (made by Data_Preparation.sql).

-- 1. Revenue Per Order by Country
-- Only countries with at least 50 orders, so a country with 1 big order cannot rank first.
SELECT Country,
	   COUNT(DISTINCT Invoice) AS Orders,
	   SUM(Revenue) AS Revenue,
	   Sum(Revenue)/Count(DISTINCT Invoice) AS Revenue_Per_Order
FROM Sales_Clean
GROUP BY Country
HAVING COUNT(DISTINCT Invoice) >= 50
ORDER BY Revenue_Per_Order DESC;

-- 2.Customer Order Behavior
SELECT
    Customer_ID,
    COUNT(DISTINCT Invoice) AS Orders,
    SUM(Quantity) AS Quantity,
    SUM(Revenue) AS Revenue,
    SUM(Revenue) / COUNT(DISTINCT Invoice) AS Average_Order_Value
FROM Sales_Clean
WHERE Customer_ID IS NOT NULL
GROUP BY Customer_ID
ORDER BY Revenue DESC;

-- 3.Product Revenue vs Quantity
SELECT  TOP 20 StockCode,
	    Max(Description)AS Description,
		SUM(Quantity) AS Quantity_Sold,
		SUM(Revenue) AS Revenue, 
		SUM(Revenue)/ NUllIF(SUM(Quantity),0) AS Revenue_Per_unit
FROM Sales_Clean
GROUP BY StockCode
ORDER BY Revenue DESC;

-- 4.High Quantity / Low Revenue Products
WITH ProductAnalysis AS
(
	SELECT StockCode,
		   MAX(Description) AS Description,
		   SUM(Quantity) AS Quantity_Sold,
		   SUM(Revenue) AS Revenue
	FROM Sales_Clean
	GROUP BY StockCode
),
Ranked As
(
	SELECT *,
		   PERCENT_RANK() OVER (ORDER BY Quantity_Sold) AS Quantity_Rank,
		   PERCENT_RANK() OVER (ORDER BY Revenue) AS Revenue_Rank
		FROM ProductAnalysis
)
SELECT *
FROM Ranked
WHERE Quantity_Rank >=0.75
AND Revenue_Rank <=0.25
ORDER BY Quantity_Sold DESC;

-- 5.Return Value by Product
SELECT TOP 20
		StockCode,
		MAX(Description) AS Description,
		ABS(SUM(Quantity)) AS Returned_Quantity,
		ABS(SUM(Revenue)) AS Return_Value
FROM Return_Clean
GROUP BY StockCode
ORDER BY Return_Value DESC;

-- 6.Return Value by Country
SELECT Country,
	   COUNT(DISTINCT Invoice) AS Return_Invoice,
		ABS(SUM(Quantity)) AS Returned_Quantity,
		ABS(SUM(Revenue)) AS Return_Value
FROM Return_Clean
GROUP BY Country
ORDER BY Return_Value DESC;

        
-- 7.Monthly Revenue Change
-- (Sales_Clean has only full months, so December 2011 no longer shows a fake drop.)
WITH MonthlySales AS 
(
	SELECT 
		YEAR(InvoiceDate) AS Sales_Year,
		MONTH(InvoiceDate) AS Sales_Month,
		Sum(Revenue) AS Revenue 
		FROM Sales_Clean
		GROUP BY YEAR(InvoiceDate),MONTH(InvoiceDate)
)
SELECT Sales_Year,
	    Sales_Month,
		Revenue,
		LAG(Revenue) OVER (ORDER BY Sales_Year,Sales_Month) AS Previous_Month_Revenue,
		Revenue - LAG(Revenue) OVER (ORDER BY Sales_Year,Sales_Month) AS Revenue_Change
FROM MonthlySales
ORDER BY Sales_Year,Sales_Month;