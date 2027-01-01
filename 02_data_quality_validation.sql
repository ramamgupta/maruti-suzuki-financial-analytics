USE maruti_financial_analytics;

SELECT COUNT(*) AS total_records
FROM stg_financials;
SELECT
    Financial_Year,
    Statement,
    COUNT(*) AS total_records
FROM stg_financials
GROUP BY Financial_Year, Statement
ORDER BY Financial_Year, Statement;

SELECT
    Company,
    Financial_Year,
    Line_Item_Key,
    COUNT(*) AS duplicate_count
FROM stg_financials
GROUP BY
    Company,
    Financial_Year,
    Line_Item_Key
HAVING COUNT(*) > 1;

SELECT
    COUNT(*) AS total_records,
    COUNT(*) - COUNT(NULLIF(TRIM(Company), ''))
        AS missing_company,
    COUNT(*) - COUNT(NULLIF(TRIM(Financial_Year), ''))
        AS missing_year,
    COUNT(*) - COUNT(NULLIF(TRIM(Line_Item_Key), ''))
        AS missing_key,
    COUNT(*) - COUNT(NULLIF(TRIM(Amount), ''))
        AS missing_amount,
    COUNT(*) - COUNT(NULLIF(TRIM(Period_End_Date), ''))
        AS missing_date,
    COUNT(*) - COUNT(NULLIF(TRIM(Unit), ''))
        AS missing_unit
FROM stg_financials;

SELECT
    SUM(CASE
        WHEN TRIM(Amount) REGEXP '^[+-]?[0-9]+([.][0-9]+)?$'
        THEN 0 ELSE 1 END) AS invalid_amounts,

    SUM(CASE
        WHEN TRIM(Line_Item_ID) REGEXP '^[0-9]+$'
        THEN 0 ELSE 1 END) AS invalid_ids,

    SUM(CASE
        WHEN Period_End_Date = CONCAT(
            RIGHT(Financial_Year, 4), '-03-31')
        THEN 0 ELSE 1 END) AS invalid_dates,

    SUM(CASE
        WHEN Line_Item_Key = CONCAT(
            Statement, '-', Line_Item_ID)
        THEN 0 ELSE 1 END) AS invalid_keys

FROM stg_financials;