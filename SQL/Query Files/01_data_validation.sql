
USE RetailSalesDB;
GO

-- =============================================
-- 1. Inspect the original dataset
-- =============================================
SELECT
    MIN(Order_Date) AS FirstOrderDate,
    MAX(Order_Date) AS LastOrderDate,
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT Order_ID) AS TotalOrders
FROM dbo.Ordersdb;
GO

-- =============================================
-- 2. Create the historical reporting view
-- Excludes records dated after October 15, 2026
-- =============================================
CREATE OR ALTER VIEW dbo.vw_Orders_Historical AS
SELECT *
FROM dbo.Ordersdb
WHERE Order_Date <= '2026-10-15';
GO

-- =============================================
-- 3. Validate the historical reporting view
-- =============================================
SELECT
    MIN(Order_Date) AS FirstOrderDate,
    MAX(Order_Date) AS LastOrderDate,
    COUNT(*) AS TotalRows,
    COUNT(DISTINCT Order_ID) AS TotalOrders,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit
FROM dbo.vw_Orders_Historical;
GO

-- =============================================
-- 4. Identify exact duplicate business records
-- Row_ID is excluded because it identifies each source row
-- =============================================
WITH DuplicateCheck AS (
    SELECT
        ROW_NUMBER() OVER (
            PARTITION BY
                Order_ID, Order_Date, Ship_Date, Ship_Mode,
                Customer_ID, Customer_Name, Segment,
                Country_Region, City, State_Province, Postal_Code,
                Region, Product_ID, Category, Sub_Category,
                Product_Name, Sales, Quantity, Discount, Profit,
                Duplicate_Check, Date_Check, Discount_Level
            ORDER BY Row_ID
        ) AS DuplicateRank
    FROM dbo.vw_Orders_Historical
)
SELECT
    COUNT(*) AS ExtraDuplicateRows
FROM DuplicateCheck
WHERE DuplicateRank > 1;
GO

-- =============================================
-- 5. Check missing values
-- =============================================
SELECT
    SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) AS MissingOrderID,
    SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS MissingOrderDate,
    SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) AS MissingCustomerID,
    SUM(CASE WHEN Product_ID IS NULL THEN 1 ELSE 0 END) AS MissingProductID,
    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) AS MissingSales,
    SUM(CASE WHEN Quantity IS NULL THEN 1 ELSE 0 END) AS MissingQuantity,
    SUM(CASE WHEN Discount IS NULL THEN 1 ELSE 0 END) AS MissingDiscount,
    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END) AS MissingProfit
FROM dbo.vw_Orders_Historical;
GO

-- =============================================
-- 6. Check invalid numeric values
-- =============================================
SELECT
    SUM(CASE WHEN Sales <= 0 THEN 1 ELSE 0 END) AS NonPositiveSales,
    SUM(CASE WHEN Quantity <= 0 THEN 1 ELSE 0 END) AS NonPositiveQuantity,
    SUM(CASE WHEN Discount < 0 OR Discount > 1
             THEN 1 ELSE 0 END) AS InvalidDiscount,
    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END) AS MissingProfit
FROM dbo.vw_Orders_Historical;
GO

-- =============================================
-- 7. Validate order and shipping dates
-- =============================================
SELECT
    SUM(CASE WHEN Ship_Date < Order_Date
             THEN 1 ELSE 0 END) AS ShipsBeforeOrder,
    SUM(CASE WHEN Ship_Date = Order_Date
             THEN 1 ELSE 0 END) AS SameDayShipping,
    SUM(CASE WHEN Order_Date > CAST(GETDATE() AS DATE)
             THEN 1 ELSE 0 END) AS FutureOrderDates
FROM dbo.vw_Orders_Historical;
GO

