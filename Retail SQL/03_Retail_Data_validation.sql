---             Retail Data validation          ---
  

USE RetailAnalysis;

-- 1. Row counts per table
SELECT 'Sales_Data' AS Table_Name, COUNT(*) AS Row_Count FROM Sales_Data
UNION ALL SELECT 'Return_Data',            COUNT(*) FROM Return_Data
UNION ALL SELECT 'Adjustment_Data',        COUNT(*) FROM Adjustment_Data
UNION ALL SELECT 'Operational_Adjustment', COUNT(*) FROM Operational_Adjustment
UNION ALL SELECT 'Zero_Value_Transaction', COUNT(*) FROM Zero_Value_Transaction;


-- 2. Reconciliation with the raw file
--    Raw "online_retail_II" has 1,067,371 rows. The cleaning notebook removed
--    34,335 exact duplicate rows, so the five tables must add up to 1,033,036.
--    Expected: Difference = 0
SELECT  (SELECT COUNT(*) FROM Sales_Data)
      + (SELECT COUNT(*) FROM Return_Data)
      + (SELECT COUNT(*) FROM Adjustment_Data)
      + (SELECT COUNT(*) FROM Operational_Adjustment)
      + (SELECT COUNT(*) FROM Zero_Value_Transaction)  AS Rows_Loaded,
        1067371 - 34335                                AS Rows_Expected,
        (SELECT COUNT(*) FROM Sales_Data)
      + (SELECT COUNT(*) FROM Return_Data)
      + (SELECT COUNT(*) FROM Adjustment_Data)
      + (SELECT COUNT(*) FROM Operational_Adjustment)
      + (SELECT COUNT(*) FROM Zero_Value_Transaction) - (1067371 - 34335) AS Difference;


-- 3.Checking Nulls 
SELECT
    SUM(CASE WHEN Invoice IS NULL THEN 1 ELSE 0 END) AS Missing_Invoice,
    SUM(CASE WHEN StockCode IS NULL THEN 1 ELSE 0 END) AS Missing_StockCode,
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END) AS Missing_Description,
    SUM(CASE WHEN InvoiceDate IS NULL THEN 1 ELSE 0 END) AS Missing_InvoiceDate,
    SUM(CASE WHEN Price IS NULL THEN 1 ELSE 0 END) AS Missing_Price,
    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Missing_Country
FROM Sales_Data;


SELECT
    SUM(CASE WHEN Invoice IS NULL THEN 1 ELSE 0 END) AS Missing_Invoice,
    SUM(CASE WHEN StockCode IS NULL THEN 1 ELSE 0 END) AS Missing_StockCode,
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END) AS Missing_Description,
    SUM(CASE WHEN InvoiceDate IS NULL THEN 1 ELSE 0 END) AS Missing_InvoiceDate,
    SUM(CASE WHEN Price IS NULL THEN 1 ELSE 0 END) AS Missing_Price,
    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Missing_Country
FROM Return_Data;

SELECT
    SUM(CASE WHEN Invoice IS NULL THEN 1 ELSE 0 END) AS Missing_Invoice,
    SUM(CASE WHEN StockCode IS NULL THEN 1 ELSE 0 END) AS Missing_StockCode,
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END) AS Missing_Description,
    SUM(CASE WHEN InvoiceDate IS NULL THEN 1 ELSE 0 END) AS Missing_InvoiceDate,
    SUM(CASE WHEN Price IS NULL THEN 1 ELSE 0 END) AS Missing_Price,
    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Missing_Country
FROM Adjustment_Data;

SELECT
    SUM(CASE WHEN Invoice IS NULL THEN 1 ELSE 0 END) AS Missing_Invoice,
    SUM(CASE WHEN StockCode IS NULL THEN 1 ELSE 0 END) AS Missing_StockCode,
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END) AS Missing_Description,
    SUM(CASE WHEN InvoiceDate IS NULL THEN 1 ELSE 0 END) AS Missing_InvoiceDate,
    SUM(CASE WHEN Price IS NULL THEN 1 ELSE 0 END) AS Missing_Price,
    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Missing_Country
FROM Operational_Adjustment;

SELECT
    SUM(CASE WHEN Invoice IS NULL THEN 1 ELSE 0 END) AS Missing_Invoice,
    SUM(CASE WHEN StockCode IS NULL THEN 1 ELSE 0 END) AS Missing_StockCode,
    SUM(CASE WHEN Description IS NULL THEN 1 ELSE 0 END) AS Missing_Description,
    SUM(CASE WHEN InvoiceDate IS NULL THEN 1 ELSE 0 END) AS Missing_InvoiceDate,
    SUM(CASE WHEN Price IS NULL THEN 1 ELSE 0 END) AS Missing_Price,
    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Missing_Country
FROM Zero_Value_Transaction;

-- 4. Customer_ID is missing on about 1 in 4 sales lines.
--    These lines stay in the sales totals but cannot be used in customer analysis.
SELECT COUNT(*) AS Sales_Lines,
       SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) AS Lines_Without_Customer_ID,
       CAST(SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS DECIMAL(5,2)) AS Percent_Without_Customer_ID
FROM Sales_Data;

-- 5. Date range. Expected: last date = 2011-12-09, so December 2011 is only 9 days.
SELECT MIN(InvoiceDate) AS First_Date, MAX(InvoiceDate) AS Last_Date
FROM Sales_Data;

-- 6. Non-product lines inside Sales_Data (postage, fees, test records, gift vouchers)
--    These are left out of Sales_Clean (see Data_Preparation.sql).
SELECT StockCode, MAX(Description) AS Description, COUNT(*) AS Lines, SUM(Revenue) AS Revenue
FROM Sales_Data
WHERE UPPER(StockCode) IN ('POST','DOT','C2','M','D','S','B','BANK CHARGES','AMAZONFEE',
                           'CRUK','ADJUST','ADJUST2','TEST001','TEST002','PADS')
   OR UPPER(StockCode) LIKE 'GIFT%'
GROUP BY StockCode
ORDER BY Revenue DESC;

-- 7.Checking Duplicates

-- OPTIONAL and SLOW (groups all 1M sales rows; can take minutes on a small laptop).
-- Exact duplicates were already removed in Python. A few lines that match on these
-- columns can still be genuine (same item scanned twice), so they are kept.
-- In my test it returned 2 groups.
SELECT Invoice,StockCode,InvoiceDate,Quantity,Price,COUNT(*) AS Duplicate_Count
FROM Sales_Data
GROUP BY Invoice,StockCode,InvoiceDate,Quantity,Price
Having COUNT(*)>1;

SELECT Invoice,StockCode,InvoiceDate,Quantity,Price,COUNT(*) AS Duplicate_Count
FROM Return_Data
GROUP BY Invoice,StockCode,InvoiceDate,Quantity,Price
Having COUNT(*)>1;

SELECT Invoice,StockCode,InvoiceDate,Quantity,Price,COUNT(*) AS Duplicate_Count
FROM Adjustment_Data
GROUP BY Invoice,StockCode,InvoiceDate,Quantity,Price
Having COUNT(*)>1;

SELECT Invoice,StockCode,InvoiceDate,Quantity,Price,COUNT(*) AS Duplicate_Count
FROM Operational_Adjustment
GROUP BY Invoice,StockCode,InvoiceDate,Quantity,Price
Having COUNT(*)>1;

SELECT Invoice,StockCode,InvoiceDate,Quantity,Price,COUNT(*) AS Duplicate_Count
FROM Zero_Value_Transaction
GROUP BY Invoice,StockCode,InvoiceDate,Quantity,Price
Having COUNT(*)>1;