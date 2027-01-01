USE maruti_financial_analytics;

CREATE TABLE Dim_FiscalYear (
    Financial_Year VARCHAR(10) PRIMARY KEY,
    Fiscal_Year_Number SMALLINT UNSIGNED NOT NULL,
    Period_End_Date DATE NOT NULL
);

INSERT INTO Dim_FiscalYear
SELECT DISTINCT
    Financial_Year,
    CAST(RIGHT(Financial_Year, 4) AS UNSIGNED),
    CAST(Period_End_Date AS DATE)
FROM stg_financials;

SELECT *
FROM Dim_FiscalYear
ORDER BY Fiscal_Year_Number;


SELECT
    Line_Item_Key,
    COUNT(DISTINCT Particulars) AS name_variants,
    COUNT(DISTINCT Statement) AS statement_variants,
    COUNT(DISTINCT Unit) AS unit_variants,
    COUNT(DISTINCT Line_Item_ID) AS id_variants
FROM stg_financials
GROUP BY Line_Item_Key
HAVING name_variants <> 1
    OR statement_variants <> 1
    OR unit_variants <> 1
    OR id_variants <> 1
    OR COUNT(NULLIF(TRIM(Particulars), '')) <> COUNT(*);
    
    
    CREATE TABLE Dim_LineItem (
    Line_Item_Key VARCHAR(100) PRIMARY KEY,
    Line_Item_ID INT UNSIGNED NOT NULL,
    Particulars VARCHAR(1000) NOT NULL,
    Statement VARCHAR(50) NOT NULL,
    Unit VARCHAR(50) NOT NULL
);

INSERT INTO Dim_LineItem
SELECT DISTINCT
    Line_Item_Key,
    CAST(Line_Item_ID AS UNSIGNED),
    TRIM(Particulars),
    Statement,
    Unit
FROM stg_financials;

SELECT COUNT(*) AS total_line_items
FROM Dim_LineItem;

SELECT
    MAX(CHAR_LENGTH(SUBSTRING_INDEX(
        TRIM(Amount), '.', 1))) AS max_integer_chars,
    MAX(CASE
        WHEN INSTR(Amount, '.') > 0
        THEN CHAR_LENGTH(SUBSTRING_INDEX(
            TRIM(Amount), '.', -1))
        ELSE 0
    END) AS max_decimal_places
FROM stg_financials;


CREATE TABLE Fact_Financials (
    Company VARCHAR(150) NOT NULL,
    Financial_Year VARCHAR(10) NOT NULL,
    Line_Item_Key VARCHAR(100) NOT NULL,
    Amount DECIMAL(30,10) NOT NULL,

    PRIMARY KEY (
        Company,
        Financial_Year,
        Line_Item_Key
    ),

    CONSTRAINT fk_fiscal_year
        FOREIGN KEY (Financial_Year)
        REFERENCES Dim_FiscalYear(Financial_Year),

    CONSTRAINT fk_line_item
        FOREIGN KEY (Line_Item_Key)
        REFERENCES Dim_LineItem(Line_Item_Key)
);

INSERT INTO Fact_Financials
    (Company, Financial_Year, Line_Item_Key, Amount)
SELECT
    Company,
    Financial_Year,
    Line_Item_Key,
    CAST(Amount AS DECIMAL(30,10))
FROM stg_financials;

SELECT COUNT(*) AS total_fact_records
FROM Fact_Financials;

SELECT
    COUNT(*) AS staging_records,
    COUNT(f.Line_Item_Key) AS matched_records,

    SUM(CASE
        WHEN f.Amount = CAST(s.Amount AS DECIMAL(30,10))
        THEN 0 ELSE 1
    END) AS amount_mismatches

FROM stg_financials s

LEFT JOIN Fact_Financials f
    ON s.Company = f.Company
    AND s.Financial_Year = f.Financial_Year
    AND s.Line_Item_Key = f.Line_Item_Key;
    
    