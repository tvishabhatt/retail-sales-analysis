---            3.Retail Customer & Product Segmentation            ---
-- (Renamed from "Predictive": these are rule-based groups, not a prediction model.)
-- All queries read from Sales_Clean (made by Data_Preparation.sql).

-- 1. High value Customers
SELECT Customer_ID,
	   COUNT(DISTINCT Invoice) AS Orders,
	   SUM(Revenue)  AS Revenue,
	   AVG(Revenue) AS Average_Line_Revenue
FROM Sales_Clean
WHERE Customer_ID IS NOT NULL
GROUP BY Customer_ID
HAVING SUM(Revenue) >=
(
	SELECT AVG(Customer_Revenue)
	FROM 
	(
		SELECT Customer_ID,
			   SUM(Revenue) AS Customer_Revenue
		 FROM Sales_Clean
		 WHERE Customer_ID IS NOT NULL
		 GROUP BY Customer_ID
	) AS Customersummary
)
ORDER BY Revenue DESC;

-- 2.Products with Above-Average Sales (more units sold than the average product)
SELECT  StockCode,
		mAX(Description) AS Description,
		SUM(Quantity) AS Quantity_Sold,
		Sum(Revenue) AS Revenue,
		Sum(Revenue)/NULLIF(Sum(Quantity),0) AS Revenue_Per_unit
From Sales_Clean
Group BY StockCode
Having Sum(Quantity) >
(
	SELECT AVG(Product_Quantity)
	FROM (
		SELECT StockCode,
			   SUM(Quantity) AS Product_Quantity
		FROM Sales_Clean
		GROUP BY StockCode
	) AS ProductSummary
) ORDER BY Quantity_Sold DESC;


-- 3. Customers At Risk of Low Engagement
-- 2 or fewer orders AND no purchase in the last 3 months of the data (before 1 Sep 2011).
-- (Without the date condition, a customer who bought last week would also count as "at risk".)
SELECT
    Customer_ID,
    COUNT(DISTINCT Invoice) AS Orders,
    SUM(Revenue) AS Revenue,
    MAX(InvoiceDate) AS Last_Purchase_Date
FROM Sales_Clean
WHERE Customer_ID IS NOT NULL
GROUP BY Customer_ID
HAVING COUNT(DISTINCT Invoice) <= 2 
     AND MAX(InvoiceDate) < '2011-09-01'
ORDER BY Last_Purchase_Date;

-- 4.Revenue Concentration - Products
WITH ProductRevenue AS
(
    SELECT
        StockCode,
        MAX(Description) AS Description,
        SUM(Revenue) AS Revenue
    FROM Sales_Clean
    GROUP BY StockCode
),
RankedProducts AS
(
    SELECT *,
        SUM(Revenue) OVER (
            ORDER BY Revenue DESC
            ROWS UNBOUNDED PRECEDING
        ) AS Cumulative_Revenue,
        SUM(Revenue) OVER () AS Total_Revenue
    FROM ProductRevenue
)
SELECT
    StockCode,
    Description,
    Revenue,
    Cumulative_Revenue,
    Cumulative_Revenue / Total_Revenue * 100
        AS Cumulative_Revenue_Percentage
FROM RankedProducts
ORDER BY Revenue DESC;

-- 5. Revenue Concentration — Customers
WITH CustomerRevenue AS
(
    SELECT
        Customer_ID,
        SUM(Revenue) AS Revenue
    FROM Sales_Clean
    WHERE Customer_ID IS NOT NULL
    GROUP BY Customer_ID
),
RankedCustomers AS
(
    SELECT *,
        SUM(Revenue) OVER (
            ORDER BY Revenue DESC
            ROWS UNBOUNDED PRECEDING
        ) AS Cumulative_Revenue,
        SUM(Revenue) OVER () AS Total_Revenue
    FROM CustomerRevenue
)
SELECT
    Customer_ID,
    Revenue,
    Cumulative_Revenue,
    Cumulative_Revenue / Total_Revenue * 100
        AS Cumulative_Revenue_Percentage
FROM RankedCustomers
ORDER BY Revenue DESC;