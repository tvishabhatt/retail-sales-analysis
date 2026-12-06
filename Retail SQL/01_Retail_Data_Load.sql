/* =====================================================================
   RETAIL SALES ANALYSIS  |  Create database, tables and load the CSV files
   Source : UCI "Online Retail II" (UK online gift retailer, Dec 2009 - Dec 2011)
   Engine : SQL Server (T-SQL)

   Run order: Data_Load -> Data_Preparation -> Data_validation ->
              Descriptive -> Diagnostic -> Customer_Segmentation -> Prescriptive
   ===================================================================== */
IF DB_ID('RetailAnalysis') IS NULL
    CREATE DATABASE RetailAnalysis;

USE RetailAnalysis;

-- All five tables share one structure (one per transaction category
-- produced by the Python cleaning notebook).

CREATE TABLE Sales_Data
(
	Invoice VARCHAR(20),
	StockCode VARCHAR(20),
	Description VARCHAR(255),
	Quantity INT,
	InvoiceDate DATETIME2,
	Price DECIMAL(18,2),
	Customer_ID INT NULL,
	Country VARCHAR(100),
	Transaction_Type VARCHAR(30),
	Revenue DECIMAL(18,2)
);

CREATE TABLE Return_Data
(
    Invoice VARCHAR(20),
    StockCode VARCHAR(20),
    Description VARCHAR(255),
    Quantity INT,
    InvoiceDate DATETIME2,
    Price DECIMAL(18,2),
    Customer_ID INT NULL,
    Country VARCHAR(100),
    Transaction_Type VARCHAR(30),
    Revenue DECIMAL(18,2)
);

CREATE TABLE Adjustment_Data
(
    Invoice VARCHAR(20),
    StockCode VARCHAR(20),
    Description VARCHAR(255),
    Quantity INT,
    InvoiceDate DATETIME2,
    Price DECIMAL(18,2),
    Customer_ID INT NULL,
    Country VARCHAR(100),
    Transaction_Type VARCHAR(30),
    Revenue DECIMAL(18,2)
);


CREATE TABLE Operational_Adjustment
(
    Invoice VARCHAR(20),
    StockCode VARCHAR(20),
    Description VARCHAR(255),
    Quantity INT,
    InvoiceDate DATETIME2,
    Price DECIMAL(18,2),
    Customer_ID INT NULL,
    Country VARCHAR(100),
    Transaction_Type VARCHAR(30),
    Revenue DECIMAL(18,2)
);


CREATE TABLE Zero_Value_Transaction
(
    Invoice VARCHAR(20),
    StockCode VARCHAR(20),
    Description VARCHAR(255),
    Quantity INT,
    InvoiceDate DATETIME2,
    Price DECIMAL(18,2),
    Customer_ID INT NULL,
    Country VARCHAR(100),
    Transaction_Type VARCHAR(30),
    Revenue DECIMAL(18,2)
);


-- NOTE: BULK INSERT needs an absolute path that the SQL Server machine can read.
-- Replace 'D:\PRACTICE OF DA\Excel\ below with the folder where you saved the CSV files from this repository.


BULK INSERT Return_Data
FROM 'D:\PRACTICE OF DA\Excel\Retail Sales, Customer & Business Performance Analysis\Retail Dataset\Online_Retail_Returns_Cancellations.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);

BULK INSERT Sales_Data
FROM 'D:\PRACTICE OF DA\Excel\Retail Sales, Customer & Business Performance Analysis\Retail Dataset\Online_Retail_Cleaned_Sales.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);

BULK INSERT Adjustment_Data
FROM 'D:\PRACTICE OF DA\Excel\Retail Sales, Customer & Business Performance Analysis\Retail Dataset\Online_Retail_Adjustments.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);

BULK INSERT Zero_Value_Transaction
FROM 'D:\PRACTICE OF DA\Excel\Retail Sales, Customer & Business Performance Analysis\Retail Dataset\Online_Retail_ZeroValue_Transactions.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);


BULK INSERT Operational_Adjustment
FROM 'D:\PRACTICE OF DA\Excel\Retail Sales, Customer & Business Performance Analysis\Retail Dataset\Online_Retail_Operational_Adjustments.csv'
WITH
(
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    TABLOCK
);


SELECT 'Sales_Data' AS Table_Name, COUNT(*) AS Row_Count FROM Sales_Data
UNION ALL SELECT 'Return_Data',            COUNT(*) FROM Return_Data
UNION ALL SELECT 'Adjustment_Data',        COUNT(*) FROM Adjustment_Data
UNION ALL SELECT 'Operational_Adjustment', COUNT(*) FROM Operational_Adjustment
UNION ALL SELECT 'Zero_Value_Transaction', COUNT(*) FROM Zero_Value_Transaction;