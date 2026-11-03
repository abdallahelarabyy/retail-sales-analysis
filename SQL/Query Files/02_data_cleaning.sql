USE RetailSalesDB;
GO

Create Or Alter View dbo.vw_Orders_Clean AS
with DuplicateCheck as (
	select *,
		Row_Number() Over (
			Partition BY 
				Order_ID, Order_Date, Ship_Date, Ship_Mode,
                Customer_ID, Customer_Name, Segment,
                Country_Region, City, State_Province, Postal_Code,
                Region, Product_ID, Category, Sub_Category,
                Product_Name, Sales, Quantity, Discount, Profit,
                Duplicate_Check, Date_Check, Discount_Level
            Order by Row_ID
         ) AS DuplicateRank
    From dbo.vw_Orders_Historical
)
select 
    Row_ID,
    Order_ID,
    Order_Date,
    Ship_Date,
    Ship_Mode,
    Customer_ID,
    Customer_Name,
    Segment,
    Country_Region,
    City,
    State_Province,
    Postal_Code,
    Region,
    Product_ID,
    Category,
    Sub_Category,
    Product_Name,
    Sales,
    Quantity,
    Discount,
    Profit,
    Duplicate_Check,
    Date_Check,
    Discount_Level
From DuplicateCheck 
where DuplicateRank = 1;
GO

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
    FROM dbo.vw_Orders_Clean
)
SELECT COUNT(*) AS RemainingExtraDuplicateRows
FROM DuplicateCheck
WHERE DuplicateRank > 1;


SELECT
    COUNT(*) AS CleanRows,
    COUNT(DISTINCT Order_ID) AS TotalOrders,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit
FROM dbo.vw_Orders_Clean;



WITH DuplicateCheck AS (
    SELECT
        Sales,
        Profit,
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
    COUNT(*) AS ExtraDuplicateRows,
    ROUND(SUM(Sales), 2) AS DuplicateSales,
    ROUND(SUM(Profit), 2) AS DuplicateProfit
FROM DuplicateCheck
WHERE DuplicateRank > 1;


SELECT
    'Historical' AS Dataset,
    COUNT(*) AS TotalRows,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit
FROM dbo.vw_Orders_Historical

UNION ALL

SELECT
    'Clean' AS Dataset,
    COUNT(*) AS TotalRows,
    ROUND(SUM(Sales), 2) AS TotalSales,
    ROUND(SUM(Profit), 2) AS TotalProfit
FROM dbo.vw_Orders_Clean;


SELECT
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit
FROM dbo.vw_Orders_Historical;

SELECT
    SUM(Sales) AS TotalSales,
    SUM(Profit) AS TotalProfit
FROM dbo.vw_Orders_Clean;
