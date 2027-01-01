USE maruti_financial_analytics;

SELECT
    d.Line_Item_ID,
    d.Line_Item_Key,
    d.Particulars,
    ROUND(f.Amount, 2) AS FY2026_Amount

FROM Dim_LineItem d

LEFT JOIN Fact_Financials f
    ON d.Line_Item_Key = f.Line_Item_Key
    AND f.Financial_Year = 'FY2026'

WHERE d.Statement = 'Balance Sheet'
    AND LOWER(d.Particulars) REGEXP
    'current asset|current liabilit|inventor|trade receiv|trade payab|total asset|total equity|equity attributable'

ORDER BY d.Line_Item_ID;

SELECT
    d.Line_Item_ID,
    d.Particulars,
    ROUND(f.Amount, 0) AS FY2026_Amount

FROM Dim_LineItem d

LEFT JOIN Fact_Financials f
    ON d.Line_Item_Key = f.Line_Item_Key
    AND f.Financial_Year = 'FY2026'

WHERE d.Statement = 'Balance Sheet'
    AND d.Line_Item_ID BETWEEN 37 AND 58

ORDER BY d.Line_Item_ID;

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

USE maruti_financial_analytics;

CREATE OR REPLACE VIEW vw_working_capital AS

WITH balance_data AS (
    SELECT
        f.Company,
        f.Financial_Year,

        MAX(CASE WHEN d.Line_Item_ID = 28
            THEN f.Amount END) AS Current_Assets,

        MAX(CASE WHEN d.Line_Item_ID = 58
            THEN f.Amount END) AS Current_Liabilities,

        MAX(CASE WHEN d.Line_Item_ID = 18
            THEN f.Amount END) AS Inventories,

        MAX(CASE WHEN d.Line_Item_ID = 21
            THEN f.Amount END) AS Trade_Receivables,

        CASE WHEN COUNT(CASE WHEN d.Line_Item_ID
            IN (52, 53) THEN 1 END) = 2
        THEN SUM(CASE WHEN d.Line_Item_ID
            IN (52, 53) THEN f.Amount END)
        END AS Trade_Payables,

        MAX(CASE WHEN d.Line_Item_ID = 29
            THEN f.Amount END) AS Total_Assets,

        MAX(CASE WHEN d.Line_Item_ID = 36
            THEN f.Amount END) AS Total_Equity

    FROM Fact_Financials f

    JOIN Dim_LineItem d
        ON f.Line_Item_Key = d.Line_Item_Key

    WHERE d.Statement = 'Balance Sheet'
        AND d.Unit = 'INR million'

    GROUP BY f.Company, f.Financial_Year
)

SELECT
    *,
    Current_Assets - Current_Liabilities
        AS Net_Working_Capital,

    Inventories + Trade_Receivables - Trade_Payables
        AS Operating_Working_Capital,

    Current_Assets / NULLIF(Current_Liabilities, 0)
        AS Current_Ratio,

    (Current_Assets - Inventories)
        / NULLIF(Current_Liabilities, 0)
        AS Quick_Ratio

FROM balance_data;

SELECT
    Financial_Year,
    ROUND(Net_Working_Capital, 0) AS NWC,
    ROUND(Operating_Working_Capital, 0) AS OWC,
    ROUND(Current_Ratio, 2) AS Current_Ratio,
    ROUND(Quick_Ratio, 2) AS Quick_Ratio
FROM vw_working_capital
ORDER BY Financial_Year;

CREATE OR REPLACE VIEW vw_cash_conversion_cycle AS

WITH direct_costs AS (
    SELECT
        f.Company,
        f.Financial_Year,

        MAX(CASE WHEN d.Line_Item_ID = 5
            THEN f.Amount END) AS Material_Cost,

        MAX(CASE WHEN d.Line_Item_ID = 6
            THEN f.Amount END) AS Stock_Purchases,

        MAX(CASE WHEN d.Line_Item_ID = 7
            THEN f.Amount END) AS Inventory_Changes

    FROM Fact_Financials f

    JOIN Dim_LineItem d
        ON f.Line_Item_Key = d.Line_Item_Key

    WHERE d.Statement = 'Income Statement'
        AND d.Line_Item_ID IN (5, 6, 7)

    GROUP BY f.Company, f.Financial_Year
),

average_balances AS (
    SELECT
        w.Company,
        w.Financial_Year,
        p.Revenue,

        (w.Trade_Receivables +
            LAG(w.Trade_Receivables) OVER fy_window)
            / 2 AS Avg_Receivables,

        (w.Inventories +
            LAG(w.Inventories) OVER fy_window)
            / 2 AS Avg_Inventory,

        (w.Trade_Payables +
            LAG(w.Trade_Payables) OVER fy_window)
            / 2 AS Avg_Payables,

        c.Material_Cost + c.Stock_Purchases
            AS Purchases_Proxy,

        c.Material_Cost + c.Stock_Purchases
            + c.Inventory_Changes AS Direct_Cost

    FROM vw_working_capital w

    JOIN vw_profitability p
        ON w.Company = p.Company
        AND w.Financial_Year = p.Financial_Year

    JOIN direct_costs c
        ON w.Company = c.Company
        AND w.Financial_Year = c.Financial_Year

    WINDOW fy_window AS (
        PARTITION BY w.Company
        ORDER BY w.Financial_Year
    )
),

cycle_data AS (
    SELECT
        Company,
        Financial_Year,

        Avg_Receivables / NULLIF(Revenue, 0)
            * 365 AS DSO,

        Avg_Inventory / NULLIF(Direct_Cost, 0)
            * 365 AS DIO,

        Avg_Payables / NULLIF(Purchases_Proxy, 0)
            * 365 AS DPO

    FROM average_balances
)

SELECT
    *,
    DSO + DIO - DPO AS Cash_Conversion_Cycle
FROM cycle_data;

SELECT
    Financial_Year,
    ROUND(DSO, 2) AS DSO,
    ROUND(DIO, 2) AS DIO,
    ROUND(DPO, 2) AS DPO,
    ROUND(Cash_Conversion_Cycle, 2) AS CCC
FROM vw_cash_conversion_cycle
ORDER BY Financial_Year;