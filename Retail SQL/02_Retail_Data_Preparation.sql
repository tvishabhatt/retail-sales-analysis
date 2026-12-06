---            Data Preparation for Analysis            ---

USE RetailAnalysis;

-- The Python notebook already cleaned the data. For the analysis, three more
-- things must be left out, otherwise they distort the results:
--   1. Non-product lines: postage, bank charges, manual entries, test records, gift vouchers
--   2. December 2011: the data stops on 9 Dec, so it is not a full month
--   3. One order of 74,215 jars (invoice 541431) that was cancelled 16 minutes later (C541433)
-- This script makes two new tables, Sales_Clean and Return_Clean.
-- All analysis files read from them. The original tables are not changed.
-- UPPER() makes the code match ignore capital letters.

DROP TABLE IF EXISTS Sales_Clean;

SELECT s.Invoice, s.StockCode, d.Description, s.Quantity, s.InvoiceDate, s.Price,
       s.Customer_ID, s.Country, s.Transaction_Type, s.Revenue
INTO Sales_Clean
FROM Sales_Data s
JOIN (SELECT StockCode, MAX(Description) AS Description
      FROM Sales_Data
      GROUP BY StockCode) d ON d.StockCode = s.StockCode
WHERE s.InvoiceDate >= '2009-12-01'
  AND s.InvoiceDate <  '2011-12-01'
  AND UPPER(s.StockCode) NOT IN ('POST','DOT','C2','M','D','S','B','BANK CHARGES','AMAZONFEE',
                                 'CRUK','ADJUST','ADJUST2','TEST001','TEST002','PADS')
  AND UPPER(s.StockCode) NOT LIKE 'GIFT%'
  AND s.Invoice <> '541431';


DROP TABLE IF EXISTS Return_Clean;

SELECT r.Invoice, r.StockCode, COALESCE(d.Description, r.Description) AS Description, r.Quantity,
       r.InvoiceDate, r.Price, r.Customer_ID, r.Country, r.Transaction_Type, r.Revenue
INTO Return_Clean
FROM Return_Data r
LEFT JOIN (SELECT StockCode, MAX(Description) AS Description
           FROM Sales_Data
           GROUP BY StockCode) d ON d.StockCode = r.StockCode
WHERE r.InvoiceDate >= '2009-12-01'
  AND r.InvoiceDate <  '2011-12-01'
  AND UPPER(r.StockCode) NOT IN ('POST','DOT','C2','M','D','S','B','BANK CHARGES','AMAZONFEE',
                                 'CRUK','ADJUST','ADJUST2','TEST001','TEST002','PADS')
  AND UPPER(r.StockCode) NOT LIKE 'GIFT%'
  AND r.Invoice <> 'C541433';


-- Check: rows, date range and revenue of the two new tables
SELECT 'Sales_Clean' AS Table_Name, COUNT(*) AS Row_Count,
       MIN(InvoiceDate) AS First_Date, MAX(InvoiceDate) AS Last_Date, SUM(Revenue) AS Revenue
FROM Sales_Clean
UNION ALL
SELECT 'Return_Clean', COUNT(*), MIN(InvoiceDate), MAX(InvoiceDate), SUM(Revenue)
FROM Return_Clean;