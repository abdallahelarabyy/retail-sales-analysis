USE RetailSalesDB;
GO

-- 1. Profitability by Discount Level
-- Compare sales, profit, and margin across discount levels.

SELECT
    Discount_Level,
    COUNT(*) AS OrderLines,
    COUNT(DISTINCT Order_ID) AS TotalOrders,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND(
        CAST(SUM(Profit) AS DECIMAL(18,4))
        / NULLIF(CAST(SUM(Sales) AS DECIMAL(18,4)), 0) * 100,
        2
    ) AS ProfitMarginPct,
    ROUND(AVG(Discount) * 100, 2) AS AvgDiscountPct
FROM dbo.vw_Orders_Clean
GROUP BY Discount_Level
ORDER BY AVG(Discount);

-- 2. Profitability by Exact Discount Percentage
-- Identify discount rates associated with losses.

SELECT
    ROUND(Discount * 100, 2) AS DiscountPct,
    COUNT(*) AS OrderLines,
    COUNT(DISTINCT Order_ID) AS TotalOrders,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND(
        CAST(SUM(Profit) AS DECIMAL(18,4))
        / NULLIF(CAST(SUM(Sales) AS DECIMAL(18,4)), 0) * 100,
        2
    ) AS ProfitMarginPct
FROM dbo.vw_Orders_Clean
GROUP BY ROUND(Discount * 100, 2)
ORDER BY DiscountPct;

-- 3. Discount Impact by Category
-- Compare profitability across discount levels within each category.

SELECT
    Category,
    Discount_Level,
    COUNT(*) AS OrderLines,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND(
        CAST(SUM(Profit) AS DECIMAL(18,4))
        / NULLIF(CAST(SUM(Sales) AS DECIMAL(18,4)), 0) * 100,
        2
    ) AS ProfitMarginPct,
    ROUND(AVG(Discount) * 100, 2) AS AvgDiscountPct
FROM dbo.vw_Orders_Clean
GROUP BY
    Category,
    Discount_Level
ORDER BY
    Category,
    AVG(Discount);

-- 4. Returned vs. Non-Returned Orders
-- Compare sales and profit for orders marked as returned.

SELECT
    CASE
        WHEN r.Order_ID IS NOT NULL THEN 'Returned'
        ELSE 'Not Returned'
    END AS ReturnStatus,
    COUNT(DISTINCT o.Order_ID) AS TotalOrders,
    ROUND(SUM(o.Sales), 2) AS TotalSales,
    ROUND(SUM(o.Profit), 2) AS TotalProfit,
    ROUND(
        CAST(SUM(o.Profit) AS DECIMAL(18,4))
        / NULLIF(CAST(SUM(o.Sales) AS DECIMAL(18,4)), 0) * 100,
        2
    ) AS ProfitMarginPct
FROM dbo.vw_Orders_Clean AS o
LEFT JOIN dbo.Returns AS r
    ON o.Order_ID = r.Order_ID
GROUP BY
    CASE
        WHEN r.Order_ID IS NOT NULL THEN 'Returned'
        ELSE 'Not Returned'
    END
ORDER BY ReturnStatus;

-- 5. Return Rate by Product Category
-- Identify categories with higher rates of returned orders.

WITH OrderReturns AS (
    SELECT DISTINCT Order_ID
    FROM dbo.Returns
)
SELECT
    o.Category,
    COUNT(DISTINCT o.Order_ID) AS TotalOrders,
    COUNT(DISTINCT CASE
        WHEN r.Order_ID IS NOT NULL THEN o.Order_ID
    END) AS ReturnedOrders,
    ROUND(
        100.0 * COUNT(DISTINCT CASE
            WHEN r.Order_ID IS NOT NULL THEN o.Order_ID
        END)
        / NULLIF(COUNT(DISTINCT o.Order_ID), 0),
        2
    ) AS ReturnRatePct,
    ROUND(SUM(o.Sales), 2) AS TotalSales,
    ROUND(SUM(o.Profit), 2) AS TotalProfit
FROM dbo.vw_Orders_Clean AS o
LEFT JOIN OrderReturns AS r
    ON o.Order_ID = r.Order_ID
GROUP BY o.Category
ORDER BY ReturnRatePct DESC;

-- 6. Return Rate by Region
-- Compare distinct orders and return rates across regions.

WITH OrderReturns AS (
    SELECT DISTINCT Order_ID
    FROM dbo.Returns
)
SELECT
    o.Region,
    COUNT(DISTINCT o.Order_ID) AS TotalOrders,
    COUNT(DISTINCT CASE
        WHEN r.Order_ID IS NOT NULL THEN o.Order_ID
    END) AS ReturnedOrders,
    ROUND(
        100.0 * COUNT(DISTINCT CASE
            WHEN r.Order_ID IS NOT NULL THEN o.Order_ID
        END)
        / NULLIF(COUNT(DISTINCT o.Order_ID), 0),
        2
    ) AS ReturnRatePct,
    ROUND(SUM(o.Sales), 2) AS TotalSales,
    ROUND(SUM(o.Profit), 2) AS TotalProfit
FROM dbo.vw_Orders_Clean AS o
LEFT JOIN OrderReturns AS r
    ON o.Order_ID = r.Order_ID
GROUP BY o.Region
ORDER BY ReturnRatePct DESC;

-- 7. Return Rate by Product Sub-Category
-- Identify sub-categories with higher returned-order rates.

WITH OrderReturns AS (
    SELECT DISTINCT Order_ID
    FROM dbo.Returns
),
SubCategoryOrders AS (
    SELECT DISTINCT
        o.Order_ID,
        o.Category,
        o.Sub_Category,
        CASE
            WHEN r.Order_ID IS NOT NULL THEN 1
            ELSE 0
        END AS IsReturned
    FROM dbo.vw_Orders_Clean AS o
    LEFT JOIN OrderReturns AS r
        ON o.Order_ID = r.Order_ID
)
SELECT
    Category,
    Sub_Category,
    COUNT(*) AS TotalOrders,
    SUM(IsReturned) AS ReturnedOrders,
    ROUND(
        100.0 * SUM(IsReturned)
        / NULLIF(COUNT(*), 0),
        2
    ) AS ReturnRatePct
FROM SubCategoryOrders
GROUP BY
    Category,
    Sub_Category
ORDER BY ReturnRatePct DESC, ReturnedOrders DESC;

-- 8. Return Rate by Order Year
-- Compare return rates across years using distinct orders.

WITH OrderReturns AS (
    SELECT DISTINCT Order_ID
    FROM dbo.Returns
),
YearlyOrders AS (
    SELECT DISTINCT
        o.Order_ID,
        YEAR(o.Order_Date) AS OrderYear,
        CASE
            WHEN r.Order_ID IS NOT NULL THEN 1
            ELSE 0
        END AS IsReturned
    FROM dbo.vw_Orders_Clean AS o
    LEFT JOIN OrderReturns AS r
        ON o.Order_ID = r.Order_ID
)
SELECT
    OrderYear,
    COUNT(*) AS TotalOrders,
    SUM(IsReturned) AS ReturnedOrders,
    ROUND(
        100.0 * SUM(IsReturned)
        / NULLIF(COUNT(*), 0),
        2
    ) AS ReturnRatePct
FROM YearlyOrders
GROUP BY OrderYear
ORDER BY OrderYear;

-- 9. Return Rate by Year and Category
-- Compare returned-order rates over time within each category.

WITH OrderReturns AS (
    SELECT DISTINCT Order_ID
    FROM dbo.Returns
),
CategoryOrders AS (
    SELECT DISTINCT
        o.Order_ID,
        YEAR(o.Order_Date) AS OrderYear,
        o.Category,
        CASE
            WHEN r.Order_ID IS NOT NULL THEN 1
            ELSE 0
        END AS IsReturned
    FROM dbo.vw_Orders_Clean AS o
    LEFT JOIN OrderReturns AS r
        ON o.Order_ID = r.Order_ID
)
SELECT
    OrderYear,
    Category,
    COUNT(*) AS TotalOrders,
    SUM(IsReturned) AS ReturnedOrders,
    ROUND(
        100.0 * SUM(IsReturned)
        / NULLIF(COUNT(*), 0),
        2
    ) AS ReturnRatePct
FROM CategoryOrders
GROUP BY
    OrderYear,
    Category
ORDER BY
    OrderYear,
    Category;

-- 10. Products in the Most Returned Orders
-- Rank products by the number of distinct returned orders containing them.

WITH ReturnedOrders AS (
    SELECT DISTINCT Order_ID
    FROM dbo.Returns
)
SELECT TOP 10
    o.Product_ID,
    o.Product_Name,
    o.Category,
    o.Sub_Category,
    COUNT(DISTINCT o.Order_ID) AS ReturnedOrders,
    ROUND(SUM(o.Sales), 2) AS SalesInReturnedOrders,
    ROUND(SUM(o.Profit), 2) AS ProfitInReturnedOrders
FROM dbo.vw_Orders_Clean AS o
INNER JOIN ReturnedOrders AS r
    ON o.Order_ID = r.Order_ID
GROUP BY
    o.Product_ID,
    o.Product_Name,
    o.Category,
    o.Sub_Category
ORDER BY
    ReturnedOrders DESC,
    ProfitInReturnedOrders ASC;