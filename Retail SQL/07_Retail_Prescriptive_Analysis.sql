---            4.Retail Prescriptive Analysis            ---
-- All queries read from Sales_Clean (made by Data_Preparation.sql).
-- The cut-off numbers (1000 units, 5000 revenue, etc.) are business rules chosen
-- for this project. A company would set its own; change them to test other rules.

-- 1. Product Action Classification
SELECT
    StockCode,
    MAX(Description) AS Description,
    SUM(Quantity) AS Quantity_Sold,
    SUM(Revenue) AS Revenue,
    CASE
        WHEN SUM(Quantity) >= 1000
             AND SUM(Revenue) >= 5000
            THEN 'High Performer'

        WHEN SUM(Quantity) >= 1000
             AND SUM(Revenue) < 5000
            THEN 'High Volume - Review Pricing'

        WHEN SUM(Quantity) < 100
             AND SUM(Revenue) < 500
            THEN 'Low Performer'

        ELSE 'Average Performer'
    END AS Product_Action
FROM Sales_Clean
GROUP BY StockCode
ORDER BY Revenue DESC;

-- 2. Country Action Classification
WITH CountryAnalysis AS
(
    SELECT
        Country,
        COUNT(DISTINCT Invoice) AS Orders,
        SUM(Revenue) AS Revenue,
        SUM(Revenue) / COUNT(DISTINCT Invoice) AS Revenue_Per_Order
    FROM Sales_Clean
    GROUP BY Country
)
SELECT
    Country,
    Orders,
    Revenue,
    Revenue_Per_Order,
    CASE
        WHEN Revenue_Per_Order < 100
             AND Orders >= 100
            THEN 'Increase Order Value'

        WHEN Revenue_Per_Order >= 500
             AND Orders >= 100
            THEN 'High Value Market'

        WHEN Orders < 50
            THEN 'Low Volume Market'

        ELSE 'Monitor'
    END AS Recommended_Action
FROM CountryAnalysis
ORDER BY Revenue DESC;

-- 3.Customer Action Classification
SELECT
    Customer_ID,
    COUNT(DISTINCT Invoice) AS Orders,
    SUM(Revenue) AS Revenue,
    CASE
        WHEN SUM(Revenue) >= 5000
             AND COUNT(DISTINCT Invoice) >= 10
            THEN 'High Value - Retain'

        WHEN SUM(Revenue) >= 2000
            THEN 'Potential High Value'

        WHEN COUNT(DISTINCT Invoice) <= 2
            THEN 'Low Engagement - Target'

        ELSE 'Regular Customer'
    END AS Recommended_Action
FROM Sales_Clean
WHERE Customer_ID IS NOT NULL
GROUP BY Customer_ID
ORDER BY Revenue DESC;

