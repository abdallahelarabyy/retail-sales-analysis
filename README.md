# Retail Sales & Profitability Analysis

An end-to-end data analysis project on four years of retail orders (the Superstore dataset). The data is checked and summarized in **Excel**, validated, cleaned and analyzed in **SQL Server**, and presented in an interactive **Power BI** dashboard.

**Business question:** where does the business make and lose money, by region, category, product, customer, discount level and returns?

**Tools:** Excel (formulas, structured tables, pivot tables) · SQL Server / T-SQL (views, CTEs, window functions) · Power BI (DAX measures, slicers, page navigation)

---

## Key Findings

These are based on the cleaned SQL dataset: 9,099 order lines, 4,539 orders, 801 customers and 1,854 products, from 3 Jan 2023 to 15 Oct 2026.

| KPI | Value |
| --- | --- |
| Total Sales | **$2,084,079** |
| Total Profit | **$270,465** |
| Profit Margin | **12.98%** |
| Orders | **4,539** |
| Average Order Value | **$459.15** |
| Return Rate | **5.75%** (261 orders) |

**1. Furniture sells well but barely makes money.**
Technology leads sales ($748K) with a 17.5% margin and Office Supplies earns 18.3%. Furniture brings in $675K but keeps only **2.83%** as profit.

| Category | Sales | Profit | Margin |
| --- | --- | --- | --- |
| Technology | $748,132 | $130,726 | 17.47% |
| Furniture | $675,418 | $19,087 | 2.83% |
| Office Supplies | $660,529 | $120,652 | 18.27% |

**2. Three sub-categories lose money.**
- **Tables** lose $14,481, **Bookcases** lose $3,024 and **Supplies** lose $1,236.
- **Copiers** are the most profitable sub-category ($44,198 profit, 36.7% margin).
- **Chairs** have high sales ($303,400) but only a 7.98% margin.

**3. Deep discounts are linked to losses.**

| Discount level | Sales | Profit | Margin |
| --- | --- | --- | --- |
| No discount | $991,580 | $294,535 | 29.70% |
| Low (≤ 20%) | $771,736 | $90,120 | 11.68% |
| Medium (21–50%) | $265,633 | −$49,330 | −18.57% |
| High (> 50%) | $55,130 | −$64,860 | −117.65% |

Order lines discounted **30% or more** make up 15.4% of sales but lose **$114,191** in total. This is an association in the data, not proof that the discounts cause the losses.

**4. Returns are concentrated in the West.**
The West has an **11.39%** return rate, against about 3% in each other region. It has 32% of orders but **64% of returns** (167 of 261). Returned orders account for $164,882 in sales. Profit figures are not adjusted for returns, so West profit is likely overstated.

**5. Regions and segments**
- West has the highest sales ($675K, 15.3% margin) and Central the lowest margin (9.2%).
- Consumer is the largest segment ($1.06M) but has the lowest margin (11.7%). Corporate has the highest (14.8%).

**6. Trend**
Sales fell 4.2% in 2024, then grew **29.8% in 2025** (to $614K, with a 13.5% margin). 2026 covers only January to mid-October, so it should not be compared with full years.

---

## Project Workflow

```text
Raw data (Superstore: Orders, Returns, People)
        │
        ├──► Excel ── data checks (duplicates, dates, return matching)
        │             discount-level column, pivot summaries, KPI sheet
        │
        └──► SQL Server (RetailSalesDB)
                │  01 Validation: date range, duplicates, missing values, invalid numbers and dates
                │  02 Cleaning: vw_Orders_Historical (≤ 2026-10-15) → vw_Orders_Clean (deduplicated)
                │  03–07 Analysis: KPIs, trends, customers, products, discounts & returns
                ▼
        Power BI dashboard (connected to vw_Orders_Clean + Returns)
```

### 1. Excel: first pass and data checks (`Excel/Sales.xlsx`)
- **Orders** (a structured table, `OrdersData`) adds three helper columns:
  - `Duplicate Check`: `COUNTIFS` on Row ID + Order ID + Product ID
  - `Date Check`: flags rows that ship before the order date
  - `Discount Level`: No / Low (≤ 20%) / Medium (≤ 50%) / High discount
- **Returns** checks that each returned order exists in Orders (`COUNTIF`) and flags duplicate returns.
- Pivot summaries: **Category**, **Sub-Category** (with profit margin), and **Discount level × Sub-Category**.
- The **Analysis Summary** sheet holds the KPIs and key insights. Unique orders are counted with `SUMPRODUCT(1/COUNTIF(...))`.

> The Excel workbook covers *all* raw rows, including orders dated after 15 Oct 2026 and 2 duplicate rows, so its totals ($2,326,534 sales, $292,297 profit) are higher than the cleaned SQL / Power BI figures.

### 2. SQL Server: validation, cleaning and analysis (`SQL/Query Files`)

| Script | What it does |
| --- | --- |
| `01_data_validation.sql` | Profiles the raw table, creates `vw_Orders_Historical` (orders up to 2026-10-15; 1,093 later rows are excluded), and checks for exact duplicates, missing values, non-positive sales or quantities, invalid discounts and ship-before-order dates |
| `02_data_cleaning.sql` | Creates `vw_Orders_Clean`, which removes exact duplicate business records with `ROW_NUMBER()` (2 rows, $380 in sales), and reconciles row counts, sales and profit between the historical and clean views |
| `03_business_kpis.sql` | Core KPIs, plus sales, profit and margin by category, region, segment, year, month and ship mode |
| `04_sales_trends.sql` | Year-over-year sales and profit growth (`LAG`), same-month-last-year growth (`LAG(..., 12)`), monthly margin and quarterly performance |
| `05_customer_analysis.sql` | Top and bottom 10 customers by sales and profit, segment performance, order-frequency distribution, annual customer counts and historical customer value |
| `06_product_profitability.sql` | Category / sub-category profitability, top products by sales, the 10 least profitable products, profit per order line and per unit, and the highest-volume products |
| `07_discount_returns_analysis.sql` | Margin by discount level and by exact discount %, discount impact by category, returned vs. non-returned orders, and return rates by category, region, sub-category and year, plus the products in the most returned orders |

**SQL techniques used:** views, CTEs, window functions (`ROW_NUMBER`, `LAG`), conditional aggregation, `NULLIF` for safe division, `LEFT JOIN` for return matching, and `COUNT(DISTINCT ...)` for order-level metrics.

### 3. Power BI: interactive dashboard (`Power BI/RetailSales.pbix`)
The dashboard connects to the `vw_Orders_Clean` view and the `Returns` table. It has 4 pages, linked by a page navigator:

| Page | Contents |
| --- | --- |
| **Overview** | KPI cards (Total Sales, Total Profit, Profit Margin, Total Orders, Average Order Value), monthly sales trend, sales and profit margin by region, profit by category |
| **Sales Analysis** | Sales and profit by month (combo chart), sales by sub-category, a detail table, and slicers for year, region, category and segment |
| **Product Profitability** | Profit by sub-category, a sales vs. profit scatter by sub-category, the 10 least profitable products, a key-insights panel, and slicers for category, sub-category and region |
| **Discounts & Returns** | Returned orders, returned sales, return rate and profit margin cards, margin by discount band, discount-impact table, return rate by category and region, and a key-insights panel |

---

## Repository Structure

```
├── Excel/
│   ├── Sales.xlsx                     # Checks, pivot summaries, KPI sheet
│   └── Raw Data/sample_-_superstore.xls
├── SQL/
│   ├── Query Files/                   # 01–07 validation, cleaning and analysis scripts
│   └── Raw Data/
│       ├── Ordersdb.csv               # Orders imported as dbo.Ordersdb
│       └── Returns.csv                # Returns imported as dbo.Returns
├── Power BI/
│   └── RetailSales.pbix               # 4-page dashboard
└── RawData/
    └── Orders.csv                     # Orders export (same data as SQL/Raw Data/Ordersdb.csv)
```

## How to Reproduce

1. **Create the database** in SQL Server: `CREATE DATABASE RetailSalesDB;`
2. **Import the CSVs** (for example with SSMS → *Import Flat File*):
   - `SQL/Raw Data/Ordersdb.csv` → `dbo.Ordersdb`
   - `SQL/Raw Data/Returns.csv` → `dbo.Returns`

   Column names must use underscores, as in the scripts (`Order_ID`, `Order_Date`, `Country_Region`, `State_Province`, `Sub_Category`, …). Dates must import as `DATE`, and Sales / Discount / Profit as decimals.
3. **Run the scripts in order**, `01` to `07`. Scripts 01 and 02 create the two views the analysis depends on.
4. **Open the dashboard** in Power BI Desktop and point the data source at your SQL Server instance (*Transform data → Data source settings*), then refresh.

## Notes & Limitations
- The dataset is the public Superstore sample with dates shifted to 2023–2026. Customer names are fictional.
- Rows dated after **15 Oct 2026** are excluded from the SQL and Power BI analysis, so 2026 is a partial year.
- Profit is not netted for returns.
- Discount findings show correlation, not causation.
