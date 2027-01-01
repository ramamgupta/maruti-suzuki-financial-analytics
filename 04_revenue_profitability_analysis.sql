USE maruti_financial_analytics;

WITH revenue_data AS (
    SELECT
        f.Company,
        y.Financial_Year,
        y.Fiscal_Year_Number,
        f.Amount AS Revenue,

        LAG(f.Amount) OVER (
            PARTITION BY f.Company
            ORDER BY y.Fiscal_Year_Number
        ) AS Revenue_PY

    FROM Fact_Financials f

    JOIN Dim_FiscalYear y
        ON f.Financial_Year = y.Financial_Year

    JOIN Dim_LineItem d
        ON f.Line_Item_Key = d.Line_Item_Key

    WHERE d.Line_Item_Key = 'Income Statement-1'
)

SELECT
    Financial_Year,
    ROUND(Revenue, 2) AS Revenue,
    ROUND(Revenue_PY, 2) AS Revenue_PY,
    ROUND(Revenue - Revenue_PY, 2) AS Revenue_Variance,
    ROUND(
        (Revenue - Revenue_PY)
        / NULLIF(Revenue_PY, 0) * 100, 2
    ) AS Revenue_Growth_YoY_Pct

FROM revenue_data
ORDER BY Fiscal_Year_Number;


CREATE OR REPLACE VIEW vw_profitability AS

WITH income_data AS (
    SELECT
        f.Company,
        f.Financial_Year,

        MAX(CASE WHEN d.Line_Item_ID = 1
            THEN f.Amount END) AS Revenue,

        CASE WHEN COUNT(CASE WHEN d.Line_Item_ID
            IN (5, 6, 7, 8, 11, 12) THEN 1 END) = 6
        THEN SUM(CASE WHEN d.Line_Item_ID
            IN (5, 6, 7, 8, 11, 12)
            THEN f.Amount END)
        END AS Operating_Expenses,

        MAX(CASE WHEN d.Line_Item_ID = 10
            THEN f.Amount END) AS Depreciation,

        MAX(CASE WHEN d.Line_Item_ID = 21
            THEN f.Amount END) AS PAT

    FROM Fact_Financials f
    JOIN Dim_LineItem d
        ON f.Line_Item_Key = d.Line_Item_Key

    WHERE d.Statement = 'Income Statement'
        AND d.Unit = 'INR million'

    GROUP BY f.Company, f.Financial_Year
)

SELECT
    *,
    Revenue - Operating_Expenses AS Operating_EBITDA,

    Revenue - Operating_Expenses
        - Depreciation AS Operating_EBIT,

    (Revenue - Operating_Expenses)
        / NULLIF(Revenue, 0) * 100 AS EBITDA_Margin_Pct,

    (Revenue - Operating_Expenses - Depreciation)
        / NULLIF(Revenue, 0) * 100 AS EBIT_Margin_Pct,

    PAT / NULLIF(Revenue, 0) * 100 AS PAT_Margin_Pct

FROM income_data;

SELECT
    Financial_Year,
    ROUND(Revenue, 0) AS Revenue,
    ROUND(Operating_EBITDA, 0) AS EBITDA,
    ROUND(Operating_EBIT, 0) AS EBIT,
    ROUND(PAT, 0) AS PAT,
    ROUND(EBITDA_Margin_Pct, 2) AS EBITDA_Margin,
    ROUND(EBIT_Margin_Pct, 2) AS EBIT_Margin,
    ROUND(PAT_Margin_Pct, 2) AS PAT_Margin
FROM vw_profitability
ORDER BY Financial_Year;

WITH cost_data AS (
    SELECT
        f.Company,
        f.Financial_Year,
        d.Line_Item_ID,

        CASE d.Line_Item_ID
            WHEN 5 THEN 'Material Costs'
            WHEN 6 THEN 'Stock-in-Trade Purchases'
            WHEN 7 THEN 'Inventory Changes'
            WHEN 8 THEN 'Employee Costs'
            WHEN 11 THEN 'Other Expenses'
            WHEN 12 THEN 'Vehicles for Own Use'
        END AS Cost_Driver,

        f.Amount AS Expense,
        f.Amount / NULLIF(p.Revenue, 0) AS Expense_Ratio

    FROM Fact_Financials f

    JOIN Dim_LineItem d
        ON f.Line_Item_Key = d.Line_Item_Key

    JOIN vw_profitability p
        ON f.Company = p.Company
        AND f.Financial_Year = p.Financial_Year

    WHERE d.Statement = 'Income Statement'
        AND d.Line_Item_ID IN (5, 6, 7, 8, 11, 12)
),

variance_data AS (
    SELECT *,
        LAG(Expense) OVER (
            PARTITION BY Company, Line_Item_ID
            ORDER BY Financial_Year
        ) AS Expense_PY,

        LAG(Expense_Ratio) OVER (
            PARTITION BY Company, Line_Item_ID
            ORDER BY Financial_Year
        ) AS Expense_Ratio_PY

    FROM cost_data
)

SELECT
    Cost_Driver,
    ROUND(Expense_PY, 0) AS Prior_Year,
    ROUND(Expense, 0) AS Current_Year,
    ROUND(Expense - Expense_PY, 0) AS YoY_Variance,
    ROUND(Expense_Ratio * 100, 2) AS Revenue_Pct,
    ROUND(
        (Expense_Ratio - Expense_Ratio_PY) * 10000, 2
    ) AS Expense_Change_bps,
    ROUND(
        (Expense_Ratio_PY - Expense_Ratio) * 10000, 2
    ) AS EBITDA_Impact_bps

FROM variance_data

WHERE Financial_Year = 'FY2026'
ORDER BY EBITDA_Impact_bps DESC;

WITH growth_data AS (
    SELECT *,

        LAG(Operating_EBITDA) OVER (
            PARTITION BY Company
            ORDER BY Financial_Year
        ) AS EBITDA_PY,

        LAG(PAT) OVER (
            PARTITION BY Company
            ORDER BY Financial_Year
        ) AS PAT_PY,

        LAG(EBITDA_Margin_Pct) OVER (
            PARTITION BY Company
            ORDER BY Financial_Year
        ) AS EBITDA_Margin_PY

    FROM vw_profitability
)

SELECT
    Financial_Year,
    ROUND(Operating_EBITDA, 0) AS EBITDA,

    ROUND(
        (Operating_EBITDA - EBITDA_PY)
        / NULLIF(EBITDA_PY, 0) * 100, 2
    ) AS EBITDA_Growth_YoY_Pct,

    ROUND(PAT, 0) AS PAT,

    ROUND(
        (PAT - PAT_PY)
        / NULLIF(PAT_PY, 0) * 100, 2
    ) AS PAT_Growth_YoY_Pct,

    ROUND(EBITDA_Margin_Pct, 2) AS EBITDA_Margin,

    ROUND(
        (EBITDA_Margin_Pct - EBITDA_Margin_PY)
        * 100, 2
    ) AS EBITDA_Margin_Change_bps

FROM growth_data
ORDER BY Financial_Year;

