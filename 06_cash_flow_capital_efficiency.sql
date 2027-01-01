USE maruti_financial_analytics;

CREATE OR REPLACE VIEW vw_cash_flow AS

WITH cash_flow_data AS (
    SELECT
        f.Company,
        f.Financial_Year,

        MAX(CASE WHEN d.Line_Item_ID = 34
            THEN f.Amount END) AS CFO,

        MAX(CASE WHEN d.Line_Item_ID = 49
            THEN f.Amount END) AS CFI,

        MAX(CASE WHEN d.Line_Item_ID = 57
            THEN f.Amount END) AS CFF,

        MAX(CASE WHEN d.Line_Item_ID = 36
            THEN f.Amount END) AS PPE_Purchases,

        MAX(CASE WHEN d.Line_Item_ID = 37
            THEN f.Amount END) AS Intangible_Purchases

    FROM Fact_Financials f

    JOIN Dim_LineItem d
        ON f.Line_Item_Key = d.Line_Item_Key

    WHERE d.Statement = 'Cash Flow'
        AND d.Unit = 'INR million'

    GROUP BY f.Company, f.Financial_Year
)

SELECT
    c.*,
    p.Revenue,
    p.PAT,

    -(c.PPE_Purchases + c.Intangible_Purchases)
        AS CAPEX,

    c.CFO + c.PPE_Purchases + c.Intangible_Purchases
        AS FCF,

    c.CFO / NULLIF(p.Revenue, 0) * 100
        AS CFO_Margin_Pct,

    (c.CFO + c.PPE_Purchases + c.Intangible_Purchases)
        / NULLIF(p.Revenue, 0) * 100
        AS FCF_Margin_Pct,

    c.CFO / NULLIF(p.PAT, 0)
        AS Quality_of_Earnings,

    -(c.PPE_Purchases + c.Intangible_Purchases)
        / NULLIF(p.Revenue, 0) * 100
        AS CAPEX_Intensity_Pct

FROM cash_flow_data c

JOIN vw_profitability p
    ON c.Company = p.Company
    AND c.Financial_Year = p.Financial_Year;
    
    SELECT
    Financial_Year,
    ROUND(CFO, 0) AS CFO,
    ROUND(CFI, 0) AS CFI,
    ROUND(CFF, 0) AS CFF,
    ROUND(CAPEX, 0) AS CAPEX,
    ROUND(FCF, 0) AS FCF,
    ROUND(Quality_of_Earnings, 2) AS Quality_of_Earnings
FROM vw_cash_flow
ORDER BY Financial_Year;

WITH cash_growth AS (
    SELECT *,

        LAG(CFO) OVER (
            PARTITION BY Company
            ORDER BY Financial_Year
        ) AS CFO_PY,

        LAG(FCF) OVER (
            PARTITION BY Company
            ORDER BY Financial_Year
        ) AS FCF_PY

    FROM vw_cash_flow
)

SELECT
    Financial_Year,

    ROUND(CFO_Margin_Pct, 2) AS CFO_Margin,

    ROUND(FCF_Margin_Pct, 2) AS FCF_Margin,

    ROUND(CAPEX_Intensity_Pct, 2) AS CAPEX_Intensity,

    ROUND(
        (CFO - CFO_PY)
        / NULLIF(CFO_PY, 0) * 100, 2
    ) AS CFO_Growth_YoY_Pct,

    CASE WHEN FCF_PY > 0
        THEN ROUND(
            (FCF - FCF_PY) / FCF_PY * 100, 2
        )
        ELSE NULL
    END AS FCF_Growth_YoY_Pct

FROM cash_growth
ORDER BY Financial_Year;

CREATE OR REPLACE VIEW vw_capital_efficiency AS

WITH capital_data AS (
    SELECT
        w.Company,
        w.Financial_Year,
        w.Total_Assets,
        w.Total_Equity,

        w.Total_Assets - w.Current_Liabilities
            AS Capital_Employed,

        p.Revenue,
        p.PAT,
        p.Operating_EBIT,
        p.PAT_Margin_Pct

    FROM vw_working_capital w

    JOIN vw_profitability p
        ON w.Company = p.Company
        AND w.Financial_Year = p.Financial_Year
),

average_capital AS (
    SELECT *,

        (Total_Assets +
            LAG(Total_Assets) OVER fy_window)
            / 2 AS Average_Total_Assets,

        (Total_Equity +
            LAG(Total_Equity) OVER fy_window)
            / 2 AS Average_Total_Equity,

        (Capital_Employed +
            LAG(Capital_Employed) OVER fy_window)
            / 2 AS Average_Capital_Employed

    FROM capital_data

    WINDOW fy_window AS (
        PARTITION BY Company
        ORDER BY Financial_Year
    )
)

SELECT
    *,

    PAT / NULLIF(Average_Total_Equity, 0)
        * 100 AS ROE_Pct,

    PAT / NULLIF(Average_Total_Assets, 0)
        * 100 AS ROA_Pct,

    Operating_EBIT
        / NULLIF(Average_Capital_Employed, 0)
        * 100 AS ROCE_Pct,

    Revenue / NULLIF(Average_Total_Assets, 0)
        AS Asset_Turnover,

    Average_Total_Assets
        / NULLIF(Average_Total_Equity, 0)
        AS Equity_Multiplier

FROM average_capital;


SELECT
    Financial_Year,
    ROUND(ROE_Pct, 2) AS ROE,
    ROUND(ROA_Pct, 2) AS ROA,
    ROUND(ROCE_Pct, 2) AS ROCE,
    ROUND(Asset_Turnover, 2) AS Asset_Turnover,
    ROUND(Equity_Multiplier, 2) AS Equity_Multiplier
FROM vw_capital_efficiency
ORDER BY Financial_Year;



WITH dupont_data AS (
    SELECT
        Company,
        Financial_Year,
        PAT_Margin_Pct,
        Asset_Turnover,
        Equity_Multiplier,
        ROE_Pct,

        PAT_Margin_Pct
            * Asset_Turnover
            * Equity_Multiplier AS DuPont_ROE_Pct,

        LAG(ROE_Pct) OVER (
            PARTITION BY Company
            ORDER BY Financial_Year
        ) AS ROE_PY

    FROM vw_capital_efficiency
)

SELECT
    Financial_Year,

    ROUND(PAT_Margin_Pct, 2) AS PAT_Margin,

    ROUND(Asset_Turnover, 2) AS Asset_Turnover,

    ROUND(Equity_Multiplier, 2) AS Equity_Multiplier,

    ROUND(DuPont_ROE_Pct, 2) AS DuPont_ROE,

    ROUND(ROE_Pct, 2) AS Direct_ROE,

    ROUND(DuPont_ROE_Pct - ROE_Pct, 6)
        AS ROE_Reconciliation_Check,

    ROUND((ROE_Pct - ROE_PY) * 100, 0)
        AS ROE_YoY_Change_bps

FROM dupont_data
ORDER BY Financial_Year;


