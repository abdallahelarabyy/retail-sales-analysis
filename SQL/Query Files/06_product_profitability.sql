USE RetailSalesDB;
GO

-- 1. Sales and Profit by Category and Sub-Category
-- Compare sales, profit, and profit margin across product
-- categories and sub-categories to identify strong and
-- weak areas of product profitability.


SELECT
    Category,
    Sub_Category,
    COUNT(DISTINCT Product_ID) AS TotalProducts,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND(
        CAST(SUM(Profit) AS DECIMAL(18,4))
        / NULLIF(CAST(SUM(Sales) AS DECIMAL(18,4)), 0) * 100,
        2
    ) AS ProfitMarginPct
FROM dbo.vw_Orders_Clean
GROUP BY
    Category,
    Sub_Category
ORDER BY
    TotalProfit DESC;



-- 2. Top 10 Products by Sales
-- Identify the products generating the highest total sales
-- and compare their profit and profit margins.

SELECT TOP 10
    Product_ID,
    Product_Name,
    Category,
    Sub_Category,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND(
        CAST(SUM(Profit) AS DECIMAL(18,4))
        / NULLIF(CAST(SUM(Sales) AS DECIMAL(18,4)), 0) * 100,
        2
    ) AS ProfitMarginPct
FROM dbo.vw_Orders_Clean
GROUP BY
    Product_ID,
    Product_Name,
    Category,
    Sub_Category
ORDER BY
    SUM(Sales) DESC;


-- 3. Bottom 10 Products by Profit
-- Identify the products with the lowest total profit
-- to highlight loss-making products for further investigation.

SELECT TOP 10
    Product_ID,
    Product_Name,
    Category,
    Sub_Category,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND(
        CAST(SUM(Profit) AS DECIMAL(18,4))
        / NULLIF(CAST(SUM(Sales) AS DECIMAL(18,4)), 0) * 100,
        2
    ) AS ProfitMarginPct
FROM dbo.vw_Orders_Clean
GROUP BY
    Product_ID,
    Product_Name,
    Category,
    Sub_Category
ORDER BY
    SUM(Profit) ASC;


-- 4. Product Profitability by Category
-- Compare overall sales, profit, number of products,
-- and profit margin across the main product categories.

SELECT
    Category,
    COUNT(DISTINCT Product_ID) AS TotalProducts,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND(
        CAST(SUM(Profit) AS DECIMAL(18,4))
        / NULLIF(CAST(SUM(Sales) AS DECIMAL(18,4)), 0) * 100,
        2
    ) AS ProfitMarginPct
FROM dbo.vw_Orders_Clean
GROUP BY Category
ORDER BY SUM(Profit) DESC;


-- 5. Product-Level Profitability
-- Compare total sales and profit with the number of
-- recorded order lines to estimate average profit per line.

SELECT
    Product_ID,
    Product_Name,
    Category,
    Sub_Category,
    COUNT(*) AS OrderLines,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND(AVG(Profit), 2) AS AvgProfitPerLine,
    ROUND(
        CAST(SUM(Profit) AS DECIMAL(18,4))
        / NULLIF(CAST(SUM(Sales) AS DECIMAL(18,4)), 0) * 100,
        2
    ) AS ProfitMarginPct
FROM dbo.vw_Orders_Clean
GROUP BY
    Product_ID,
    Product_Name,
    Category,
    Sub_Category
ORDER BY
    AvgProfitPerLine DESC;

-- 6. Product Sales Volume and Profit per Unit
-- Compare quantities sold, total profit, and average profit per unit.

SELECT
    Product_ID,
    Product_Name,
    Category,
    Sub_Category,
    SUM(Quantity) AS UnitsSold,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND(
        CAST(SUM(Profit) AS DECIMAL(18,4))
        / NULLIF(SUM(Quantity), 0),
        2
    ) AS AvgProfitPerUnit,
    ROUND(
        CAST(SUM(Sales) AS DECIMAL(18,4))
        / NULLIF(SUM(Quantity), 0),
        2
    ) AS AvgSalesPerUnit
FROM dbo.vw_Orders_Clean
GROUP BY
    Product_ID,
    Product_Name,
    Category,
    Sub_Category
ORDER BY
    UnitsSold DESC;

-- 7. Highest-Volume Products
-- Identify high-demand products and evaluate their profitability.

SELECT TOP 10
    Product_ID,
    Product_Name,
    Category,
    Sub_Category,
    SUM(Quantity) AS UnitsSold,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit,
    ROUND(
        CAST(SUM(Profit) AS DECIMAL(18,4))
        / NULLIF(CAST(SUM(Sales) AS DECIMAL(18,4)), 0) * 100,
        2
    ) AS ProfitMarginPct
FROM dbo.vw_Orders_Clean
GROUP BY
    Product_ID,
    Product_Name,
    Category,
    Sub_Category
ORDER BY
    UnitsSold DESC;


