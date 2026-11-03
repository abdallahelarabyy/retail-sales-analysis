USE RetailSalesDB 
GO

-- 1. Top 10 Customers by Sales
-- Identify the customers generating the highest total
-- sales and evaluate their order volume, total profit,
-- and profit margin.

Select Top 10 
	Customer_ID,
	Customer_Name,
	Count(Distinct Order_ID) AS TotalOrders,
	Round(Sum(Sales), 2) AS TotalSales,
	Round(Sum(Profit), 2) AS TotalProfit,
	Round(Sum(Profit) *100 / NULLIF(Sum(Sales), 0), 2) AS ProfitMarginPct
from dbo.vw_Orders_Clean
group by 
	Customer_ID,
	Customer_Name
Order By
	TotalSales Desc;

-- 2. Top 10 Customers by Profit
-- Identify the customers generating the highest total
-- profit to understand which customers contribute most
-- to overall profitability.

Select Top 10 
	Customer_ID,
	Customer_Name,
	Count(Distinct Order_ID) AS TotalOrders,
	Round(Sum(Sales), 2) AS TotalSales,
	Round(Sum(Profit), 2) AS TotalProfit,
	Round(Sum(Profit) *100 / NULLIF(Sum(Sales), 0), 2) AS ProfitMarginPct
from dbo.vw_Orders_Clean
group by 
	Customer_ID,
	Customer_Name
Order By
	TotalProfit Desc;

-- 3. Top 10 Customers by Lowest Profit
-- Identify customers with the lowest total profit,
-- including loss-making customers, for further
-- investigation into potential profitability issues.

Select Top 10 
	Customer_ID,
	Customer_Name,
	Count(Distinct Order_ID) AS TotalOrders,
	Round(Sum(Sales), 2) AS TotalSales,
	Round(Sum(Profit), 2) AS TotalProfit,
	Round(Sum(Profit) *100 / NULLIF(Sum(Sales), 0), 2) AS ProfitMarginPct
from dbo.vw_Orders_Clean
group by 
	Customer_ID,
	Customer_Name
Order By
	TotalProfit Asc;

-- 4. Customer Segment Performance
-- Compare sales, profit, order volume, and profit margin
-- across Consumer, Corporate, and Home Office segments.

Select
 Segment,
 Round(Sum(Sales), 2) AS TotalSales,
 Round(Sum(Profit), 2) AS TotalProfit,
 Count(Distinct Order_ID) AS TotalOrders,
 Round(Sum(Profit) *100/ NULLIF(Sum(Sales),0), 2) AS ProfitMarginPct
from dbo.vw_Orders_Clean
Group by 
	Segment
Order by
	TotalSales Desc;

-- 5. Customer Order Frequency
-- Group customers by the number of distinct orders they
-- place to examine purchasing frequency and its
-- relationship with average sales and profit.

with CustomerOrders AS (
	Select
		Customer_ID,
		Customer_Name,
		count(distinct Order_ID) as TotalOrders,
		Round(Sum(Sales), 2) AS TotalSales,
		Round(Sum(Profit), 2) AS TotalProfit
	from dbo.vw_Orders_Clean
	group By
		Customer_ID,
		Customer_Name
)
Select 
	TotalOrders,
	count(*) AS NumberOfCustomers,
	Round(Avg(TotalSales), 2) AS AvgCustomerSales,
	Round(Avg(TotalProfit), 2) AS AvgCustomerProfit
From CustomerOrders
Group By TotalOrders
Order By TotalOrders;

-- 6. Annual Customer and Business Performance
-- Compare annual customer counts, order volume, sales,
-- profit, and profit margin to understand performance
-- changes over time.

Select
 Year(Order_Date) AS OrderYear,
 Count(Distinct Customer_ID) AS TotalCustomers,
 Count(Distinct Order_ID) AS TotalOrders,
 Round(Sum(Sales), 2) AS TotalSales,
 Round(Sum(Profit), 2) AS TotalProfit,
 Round(Sum(Profit) *100/ NULLIF(Sum(Sales),0), 2) AS ProfitMarginPct
from dbo.vw_Orders_Clean
Group by 
	Year(Order_Date)
Order by
	OrderYear;

-- 7. Historical Customer Value
-- Aggregate each customer's sales, profit, and orders
-- across the available historical period, ranking
-- customers by sales to identify high-value customers.
-- This represents historical value, not predicted CLV.

Select
	Customer_ID,
	Customer_Name,
	Count(Distinct Order_ID) AS TotalOrders,
	Round(Sum(Sales), 2) AS TotalSales,
	Round(Sum(Profit), 2) AS TotalProfit,
	Round(Sum(Profit) *100 / NULLIF(Sum(Sales), 0), 2) AS ProfitMarginPct
from dbo.vw_Orders_Clean
group by 
	Customer_ID,
	Customer_Name
Order By
	Sum(Sales) Desc;



