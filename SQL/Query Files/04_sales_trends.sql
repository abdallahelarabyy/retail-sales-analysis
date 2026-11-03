USE RetailSalesDB
GO

-- 1. Year-over-Year Sales Growth
-- Calculate annual sales and compare each year with
-- the previous year to measure sales growth or decline.

with YearlySales AS (
	Select
		Year(Order_Date) AS OrderYear,
		Sum(Sales) AS TotalSales
	from dbo.vw_orders_clean
	Group By Year(Order_Date)
),
SaleswithPreviousYear AS (
	Select 
		OrderYear,
		TotalSales,
		LAG(TotalSales) Over (
			Order By OrderYear
		) AS PreviousYearSales
	from YearlySales
)
Select 
	OrderYear,
	Round(TotalSales, 2) AS TotalSales,
	Round(PreviousYearSales, 2) AS PreviousYearSales,
	Round(
		(TotalSales - PreviousYearSales) *100 / NULLIF(PreviousYearSales,0), 2) AS SalesGrowthPct
from SalesWithPreviousYear
Order By OrderYear;

-- 2. Year-over-Year Profit Growth
-- Calculate annual profit and compare it with the
-- previous year to evaluate profitability trends.

with YearlyProfit AS (
	Select 
		Year(Order_date) as OrderYear,
		Sum(Profit) AS TotalProfit
	from dbo.vw_Orders_Clean
	Group BY Year(Order_Date)
),
ProfitwithPreviousYear AS (
	Select 
		OrderYear,
		TotalProfit,
		LAG(TotalProfit) Over (
			Order By OrderYear ) AS PreviousYearProfit
	from YearlyProfit
)
Select 
	OrderYear,
	Round(TotalProfit, 2) AS TotaProfit,
	Round(PreviousYearProfit, 2) AS PreviousYearProfit,
	Round((TotalProfit - previousYearProfit) *100 / NULLIF(PreviousYearProfit, 0), 2) AS ProfitGrowthPct
from ProfitwithPreviousYear
Order BY OrderYear;

-- 3. Year-over-Year Monthly Sales Growth
-- Compare each month's sales with the same month in
-- the previous year to identify growth patterns
-- and potential seasonal trends.

with MonthlySales AS (
	Select
		Month(Order_Date) AS OrderMonth,
		Year(Order_Date) AS OrderYear,
		Sum(Sales) AS TotalSales
	from dbo.vw_orders_clean
	Group By Year(Order_Date),
			 Month(Order_Date)
),
SaleswithPreviousYear AS (
	Select 
		OrderYear,
		OrderMonth,
		TotalSales,
		LAG(TotalSales ,12) Over (
			Order By OrderYear,
					OrderMonth
		) AS PreviousYearSales
	from MonthlySales
)
Select 
	OrderYear,
	OrderMonth,
	Round(TotalSales, 2) AS TotalSales,
	Round(PreviousYearSales, 2) AS PreviousYearSales,
	Round(
		(TotalSales - PreviousYearSales) *100 / NULLIF(PreviousYearSales,0), 2) AS SalesGrowthPct
from SalesWithPreviousYear
Order By OrderYear,
		 OrderMonth;

-- 4. Year-over-Year Monthly Profit Growth
-- Compare monthly profit with the same month in the
-- previous year to identify changes in profitability.
-- Interpret growth rates carefully when previous-year
-- profit is negative or close to zero.

with MonthlyProfit AS (
	Select
		Month(Order_Date) AS OrderMonth,
		Year(Order_date) as OrderYear,
		Sum(Profit) AS TotalProfit
	from dbo.vw_Orders_Clean
	Group BY Year(Order_Date),
			Month(Order_Date)
),
ProfitwithPreviousYear AS (
	Select 
		OrderYear,
		OrderMonth,
		TotalProfit,
		LAG(TotalProfit ,12) Over (
			Order By OrderYear , OrderMonth ) AS PreviousYearProfit
	from MonthlyProfit
)
Select 
	OrderYear,
	OrderMonth,
	Round(TotalProfit, 2) AS TotaProfit,
	Round(PreviousYearProfit, 2) AS PreviousYearProfit,
	Round((TotalProfit - previousYearProfit) *100 / NULLIF(PreviousYearProfit, 0), 2) AS ProfitGrowthPct
from ProfitwithPreviousYear
Order BY OrderYear,
		 OrderMonth;

-- 5. Monthly Profit Margin
-- Calculate monthly sales, profit, and profit margin
-- to identify the most and least profitable months.

Select 
	Year(Order_Date) AS YearOrder,
	Month(Order_Date) AS MonthOrder,
	Round(Sum(Sales), 2) AS TotalSales,
	Round(Sum(Profit), 2) AS TotalProfit,
	Round(Sum(Profit) * 100 /NULLIF(Sum(Sales), 0), 2) AS ProfitMarginPct
From dbo.vw_Orders_Clean
group by Year(Order_Date),
		Month(Order_Date)
Order by YearOrder,
		 MonthOrder;

-- 6. Quarterly Performance
-- Aggregate sales, profit, order count, and profit
-- margin by quarter to compare performance and identify
-- potential seasonal patterns.

Select 
	Year(Order_Date) AS OrderYear,
	Datepart(Quarter, Order_Date) AS OrderQuarter,
	Round(Sum(Sales), 2) AS TotalSales,
	Round(Sum(Profit), 2) AS TotalProfit,
	count(Distinct Order_ID) AS TotalOrders,
	Round(Sum(Profit) * 100 /NULLIF(Sum(Sales), 0), 2) AS ProfitMarginPct
from dbo.vw_Orders_Clean
Group By Year(Order_Date),
		Datepart(Quarter, Order_Date)
Order By 
	OrderYear,
	OrderQuarter;

	
	
