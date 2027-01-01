USE maruti_financial_analytics;

WITH validation_data AS (
    SELECT
        Company,
        Financial_Year,

        MAX(CASE WHEN Line_Item_Key = 'Income Statement-2'
            THEN Amount END) AS Other_Income,

        MAX(CASE WHEN Line_Item_Key = 'Income Statement-13'
            THEN Amount END) AS Total_Expenses,

        MAX(CASE WHEN Line_Item_Key = 'Income Statement-14'
            THEN Amount END) AS Associates_Profit,

        MAX(CASE WHEN Line_Item_Key = 'Income Statement-15'
            THEN Amount END) AS JV_Profit,

        MAX(CASE WHEN Line_Item_Key = 'Income Statement-16'
            THEN Amount END) AS Reported_PBT,

        MAX(CASE WHEN Line_Item_Key = 'Income Statement-20'
            THEN Amount END) AS Total_Tax,

        MAX(CASE WHEN Line_Item_Key = 'Balance Sheet-46'
            THEN Amount END) AS Non_Current_Liabilities

    FROM Fact_Financials
    GROUP BY Company, Financial_Year
)

SELECT
    v.Financial_Year,

    ROUND(
        p.Revenue + v.Other_Income
        - v.Total_Expenses
        + v.Associates_Profit + v.JV_Profit
        - v.Reported_PBT, 2
    ) AS PBT_Check,

    ROUND(
        v.Reported_PBT - v.Total_Tax - p.PAT, 2
    ) AS PAT_Check,

    ROUND(
        w.Total_Assets - w.Total_Equity
        - w.Current_Liabilities
        - v.Non_Current_Liabilities, 2
    ) AS Balance_Sheet_Check

FROM validation_data v

JOIN vw_profitability p
    ON v.Company = p.Company
    AND v.Financial_Year = p.Financial_Year

JOIN vw_working_capital w
    ON v.Company = w.Company
    AND v.Financial_Year = w.Financial_Year

ORDER BY v.Financial_Year;

SELECT
    d.Line_Item_ID,
    d.Line_Item_Key,
    d.Particulars,
    ROUND(f.Amount, 2) AS FY2026_Amount

FROM Dim_LineItem d

LEFT JOIN Fact_Financials f
    ON d.Line_Item_Key = f.Line_Item_Key
    AND f.Financial_Year = 'FY2026'

WHERE d.Statement = 'Cash Flow'
    AND d.Line_Item_ID >= 58

ORDER BY d.Line_Item_ID;

WITH cash_balances AS (
    SELECT
        Company,
        Financial_Year,

        MAX(CASE WHEN Line_Item_Key = 'Cash Flow-59'
            THEN Amount END) AS Reported_Net_Movement,

        MAX(CASE WHEN Line_Item_Key = 'Cash Flow-60'
            THEN Amount END) AS Opening_Cash,

        MAX(CASE WHEN Line_Item_Key = 'Cash Flow-61'
            THEN Amount END) AS Closing_Cash

    FROM Fact_Financials
    GROUP BY Company, Financial_Year
)

SELECT
    b.Financial_Year,

    ROUND(c.CFO + c.CFI + c.CFF, 2)
        AS Calculated_Net_Movement,

    ROUND(b.Reported_Net_Movement, 2)
        AS Reported_Net_Movement,

    ROUND(
        c.CFO + c.CFI + c.CFF
        - b.Reported_Net_Movement, 2
    ) AS Cash_Movement_Check,

    ROUND(
        b.Opening_Cash + b.Reported_Net_Movement
        - b.Closing_Cash, 2
    ) AS Cash_Balance_Check

FROM cash_balances b

JOIN vw_cash_flow c
    ON b.Company = c.Company
    AND b.Financial_Year = c.Financial_Year

ORDER BY b.Financial_Year;




