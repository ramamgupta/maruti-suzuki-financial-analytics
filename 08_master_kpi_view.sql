USE maruti_financial_analytics;

CREATE OR REPLACE VIEW vw_master_kpis AS

SELECT
    p.Company,
    p.Financial_Year,

    p.Revenue,
    p.Operating_Expenses,
    p.Operating_EBITDA,
    p.Operating_EBIT,
    p.PAT,
    p.EBITDA_Margin_Pct,
    p.EBIT_Margin_Pct,
    p.PAT_Margin_Pct,

    w.Current_Assets,
    w.Current_Liabilities,
    w.Net_Working_Capital,
    w.Operating_Working_Capital,
    w.Current_Ratio,
    w.Quick_Ratio,

    cc.DSO,
    cc.DIO,
    cc.DPO,
    cc.Cash_Conversion_Cycle,

    c.CFO,
    c.CFI,
    c.CFF,
    c.CAPEX,
    c.FCF,
    c.CFO_Margin_Pct,
    c.FCF_Margin_Pct,
    c.Quality_of_Earnings,
    c.CAPEX_Intensity_Pct,

    r.ROE_Pct,
    r.ROA_Pct,
    r.ROCE_Pct,
    r.Asset_Turnover,
    r.Equity_Multiplier,

    r.PAT_Margin_Pct * r.Asset_Turnover
        * r.Equity_Multiplier AS DuPont_ROE_Pct

FROM vw_profitability p

LEFT JOIN vw_working_capital w
    ON p.Company = w.Company
    AND p.Financial_Year = w.Financial_Year

LEFT JOIN vw_cash_conversion_cycle cc
    ON p.Company = cc.Company
    AND p.Financial_Year = cc.Financial_Year

LEFT JOIN vw_cash_flow c
    ON p.Company = c.Company
    AND p.Financial_Year = c.Financial_Year

LEFT JOIN vw_capital_efficiency r
    ON p.Company = r.Company
    AND p.Financial_Year = r.Financial_Year;
    
    
    
    
    
SELECT COUNT(*) AS Total_Records
FROM vw_master_kpis;

SELECT
    Financial_Year,
    ROUND(Revenue, 0) AS Revenue,
    ROUND(Operating_EBITDA, 0) AS EBITDA,
    ROUND(PAT, 0) AS PAT,
    ROUND(FCF, 0) AS FCF,
    ROUND(Current_Ratio, 2) AS Current_Ratio,
    ROUND(ROE_Pct, 2) AS ROE,
    ROUND(ROCE_Pct, 2) AS ROCE
FROM vw_master_kpis
ORDER BY Financial_Year;



