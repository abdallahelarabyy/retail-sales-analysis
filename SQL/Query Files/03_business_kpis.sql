USE RetailSalesDB
GO

-- 1. Core Business KPIs
-- Calculate the main performance indicators for the business:
-- total sales, total profit, overall profit margin, number of
-- distinct orders, and average order value.
-- These metrics provide a high-level overview of business performance.

Select 
	round(sum(Sales), 2) as TotalSales,
	round(sum(Profit), 2) as TotalProfit,
	round(sum(Profit) * 100 / NULLIF(sum(Sales),0) ,2) AS ProfitMargin,
	count(Distinct Order_ID) as TotalOrders,
	round(sum(Sales) / NULLIF(count(distinct Order_ID), 0), 2) AS AvgOrderValue
from dbo.vw_orders_clean;

-- 2. Sales and Profitability by Product Category
-- Compare total sales, total profit, and profit margin across
-- product categories to identify the categories that generate
-- the most revenue and those that retain the highest percentage
-- of sales as profit.
-- Results are sorted by total sales in descending order.


Select 
	Category,
	round(sum(Sales) ,2) as TotalSales,
	round(sum(Profit) ,2) as TotalProfit,
	(round(Cast(sum(Profit) AS Decimal(12,4)) / NULLIF(Cast(sum(Sales) AS Decimal(12,4)) ,0) ,4)) * 100 AS ProfitMarginPct
from dbo.vw_Orders_clean
group by Category
Order by TotalSales Desc;

-- 3. Sales and Profitability by Region
-- Evaluate business performance across geographical regions.
-- Compare sales, profit, profit margin, and distinct order volume
-- to identify the strongest-performing regions and areas that
-- may require further investigation.

Select 
	Region,
	Round(Sum(Sales) ,2) AS TotalSales,
	Round(Sum(Profit) ,2) AS TotalProfit,
	Round(Cast(Sum(Profit) AS Decimal(12,4)) / NULLIF(Cast(Sum(Sales) AS Decimal(12,4)) ,0) ,5) * 100 
		AS ProfitMarginPct,
	Count(Distinct Order_ID) AS TotalOrders
from dbo.vw_Orders_Clean
Group by Region
Order by TotalSales Desc;

-- 4. Sales and Profitability by Customer Segment
-- Compare Consumer, Corporate, and Home Office customers
-- based on sales, profit, profit margin, and order volume.
-- This analysis helps identify the largest customer segment
-- and the segment with the strongest profit margin.


Select 
	Segment,
	Round(Sum(Sales) ,2) AS TotalSales,
	Round(Sum(Profit) ,2) AS TotalProfit,
	Round(Cast(Sum(Profit) AS Decimal(12,4)) / NULLIF(Cast(Sum(Sales) AS Decimal(12,4)) ,0) ,5) * 100 
		AS ProfitMarginPct,
	Count(Distinct Order_ID) AS TotalOrders
from dbo.vw_Orders_Clean
Group by Segment
Order by TotalSales Desc;

-- 5. Annual Sales and Profit Trends
-- Aggregate sales, profit, and distinct orders by year to
-- evaluate changes in business performance over time.
-- Note: The final reporting year may be incomplete, so it
-- should not be compared directly with full years.

Select 
	year(Order_Date) AS OrderYear,
	Round(Sum(Sales), 2) AS TotalSales,
	Round(Sum(Profit), 2) AS TotalProfit,
	Count(Distinct Order_ID) as TotalOrders
from dbo.vw_Orders_Clean
Group BY Year(Order_Date)
Order BY OrderYear;

-- 6. Monthly Sales and Profit Trends
-- Break down sales, profit, and order volume by year and month
-- to identify seasonal patterns, high-performing periods,
-- and months with unusually low or negative profitability.
-- Grouping by both year and month keeps the same month in
-- different years separate for accurate comparisons.

Select
	year(Order_Date) AS OrderYear,
	Month(Order_Date) AS OrderMonth,
	Round(Sum(Sales), 2) AS TotalSales,
	Round(Sum(Profit), 2) AS TotalProfit,
	Count(Distinct Order_ID) as TotalOrders
from dbo.vw_Orders_Clean
Group BY Year(Order_Date),
		 Month(Order_Date)

Order BY OrderYear,
		 OrderMonth;

-- 7. Sales and Profitability by Shipping Mode
-- Compare business performance across shipping methods.
-- Analyze sales, profit, profit margin, and distinct orders
-- to understand how revenue and profitability are distributed
-- among shipping modes.
-- Note: These results do not measure actual shipping costs.


Select
	Ship_Mode,
	Round(Sum(Sales), 2) AS TotalSales,
	Round(Sum(Profit), 2) AS TotalProfit,
	Round(Sum(Profit) / NULLIF(Sum(Sales) ,0), 2) *100 AS ProfitMarginPct,
	Count(Distinct Order_ID) AS TotalOrders
from dbo.vw_Orders_clean
Group By Ship_mode
Order By TotalSales Desc;

