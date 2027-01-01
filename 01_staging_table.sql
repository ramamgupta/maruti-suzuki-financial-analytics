USE maruti_financial_analytics;

CREATE TABLE IF NOT EXISTS stg_financials (
    Particulars VARCHAR(1000),
    Line_Item_ID VARCHAR(30),
    Financial_Year VARCHAR(10),
    Amount VARCHAR(64),
    Statement VARCHAR(50),
    Line_Item_Key VARCHAR(100),
    Company VARCHAR(150),
    Period_End_Date VARCHAR(30),
    Unit VARCHAR(50)
) DEFAULT CHARACTER SET utf8mb4;

SHOW TABLES;