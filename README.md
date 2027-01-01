# Maruti Suzuki | Financial Performance Analytics

**FY2022–FY2026 · Consolidated financial statements · FP&A and financial statement analysis**

An end-to-end financial analytics portfolio project by **Ramam Gupta**, combining Excel, Power BI and MySQL to evaluate revenue growth, profitability, operating costs, working capital, cash generation and capital efficiency.

**Explore the project:** [Dashboard previews](#dashboard-preview) · [Power BI dashboard](Maruti%20Suzuki%20-%20Financial%20Performance%20Dashboard.pbix) · [Financial analysis report (PDF)](Financial%20Analysis%20Report.pdf)

## Business objective

Assess how Maruti Suzuki's financial performance evolved over five fiscal years and identify the drivers of growth, margin compression, liquidity and returns on capital. The analysis is designed as a management reporting and financial planning & analysis (FP&A) case study.

## Tools and data workflow

| Tool | Role |
|---|---|
| Microsoft Excel | Financial statement preparation and working model |
| Power Query and Power BI | Data transformation, financial measures, interactive reporting and visual analysis |
| MySQL | Independent relational modelling, SQL-based KPI calculations, variance analysis and reconciliation |

```mermaid
flowchart LR
    A[Consolidated financial statements] --> B[Excel working model]
    B --> C[Power Query and Power BI]
    C --> D[Interactive dashboard]
    C --> E[Cleaned fact CSV]
    E --> F[MySQL staging and validation]
    F --> G[Fact and dimension tables]
    G --> H[SQL KPI views and reconciliation]
```

Power BI and MySQL are complementary analysis layers. The Power BI file uses the Excel-based workflow; it is not currently connected live to the MySQL database.

## Dataset and modelling

- Five financial years: FY2022–FY2026.
- Three statements: income statement, balance sheet and cash flow statement.
- 683 financial records and 149 distinct financial line items.
- Consolidated amounts are expressed in **₹ million**, unless labelled as percentages, days, multiples or basis points.
- Source: Maruti Suzuki India Ltd. consolidated financial statements, as originally reported, as captured in the project working model.

The SQL model uses a financial fact table with fiscal-year and financial-line-item dimensions. Its grain is one record per company, financial year and line-item key.

| Database object | Purpose |
|---|---|
| `stg_financials` | Raw staging data |
| `Dim_FiscalYear` | Fiscal-year attributes |
| `Dim_LineItem` | Statement, line-item and unit attributes |
| `Fact_Financials` | Typed financial values |
| `vw_profitability` | Revenue, earnings and margins |
| `vw_working_capital` | Working capital and liquidity |
| `vw_cash_conversion_cycle` | Receivable, inventory and payable days |
| `vw_cash_flow` | Cash flow, CAPEX and free cash flow |
| `vw_capital_efficiency` | Return ratios and capital efficiency |
| `vw_master_kpis` | Consolidated annual KPI layer |

## Dashboard preview

The four dashboard pages use FY2026 as the selected period for headline KPIs and display historical trends where appropriate.

### 1. Executive Overview

Revenue, year-on-year growth, operating EBITDA, profit after tax, free cash flow and profitability trends.

![Executive Overview](Dashboard%20Screenshots/01_Executive_Overview.png)

### 2. Profitability & Cost Drivers

Operating expense variance, cost mix and a basis-point bridge explaining changes in EBITDA margin.

![Profitability and Cost Drivers](Dashboard%20Screenshots/02_Profitability_Cost_Drivers.png)

### 3. Working Capital & Liquidity

Net and operating working capital, current and quick ratios, cash conversion cycle and its components.

![Working Capital and Liquidity](Dashboard%20Screenshots/03_Working_Capital_Liquidity.png)

### 4. Cash Flow & Capital Efficiency

Operating, investing and financing cash flows, CAPEX, FCF, ROE, ROCE, ROA and DuPont analysis.

![Cash Flow and Capital Efficiency](Dashboard%20Screenshots/04_Cash_Flow_Capital_Efficiency.png)

## Financial performance highlights

All monetary values below are in ₹ million.

| Metric | FY2022 | FY2023 | FY2024 | FY2025 | FY2026 |
|---|---:|---:|---:|---:|---:|
| Revenue from operations | 883,298 | 1,175,713 | 1,418,582 | 1,529,130 | 1,833,160 |
| Operating EBITDA | 57,062 | 110,177 | 185,263 | 201,563 | 214,562 |
| EBITDA margin | 6.46% | 9.37% | 13.06% | 13.18% | 11.70% |
| Profit after tax | 38,795 | 82,110 | 134,882 | 145,002 | 146,795 |
| Operating cash flow | 18,405 | 92,514 | 168,011 | 161,362 | 190,999 |
| Free cash flow | -16,188 | 29,041 | 76,012 | 54,956 | 87,023 |
| Current ratio | 0.99x | 0.58x | 0.87x | 0.97x | 1.07x |
| Cash conversion cycle (days) | — | -20.57 | -24.72 | -28.87 | -20.77 |
| ROE | — | 14.02% | 18.30% | 15.95% | 14.43% |
| ROCE | — | 13.42% | 17.25% | 15.25% | 13.76% |

### Key findings

- **Growth with margin pressure:** FY2026 revenue increased 19.88% year on year, while operating EBITDA grew 6.45% and PAT grew 1.24%. EBITDA margin declined by approximately 148 basis points to 11.70%.
- **Material cost pressure:** Material costs represented 60.91% of FY2026 revenue. Their increasing revenue share contributed approximately 381 basis points of negative EBITDA margin impact, partly offset by favourable changes in other operating costs.
- **Improved liquidity:** Net working capital turned positive at ₹24,772 million in FY2026 and the current ratio increased to 1.07x. The quick ratio of 0.76x indicates continued dependence on inventories among current assets.
- **Working capital trade-offs:** The cash conversion cycle remained negative at -20.77 days, but was less favourable than FY2025 (-28.87 days). Higher inventory days and lower payable days were important drivers.
- **Stronger free cash flow:** FY2026 free cash flow reached ₹87,023 million, an increase of 58.35%, supported by higher operating cash generation and lower CAPEX than FY2025.
- **Capital efficiency:** FY2026 ROE fell to 14.43% and ROCE to 13.76%. DuPont analysis highlights the effect of a lower PAT margin, despite improved asset turnover.

## FP&A implications

- Monitor material-cost-to-revenue variance, investigate procurement and cost drivers, and incorporate cost sensitivities into planning.
- Track inventory days, receivable days and payable days to balance operational needs with liquidity.
- Review capital expenditure against cash-generation capacity and monitor returns on invested capital.
- Use the annual KPI layer as a basis for management reviews and future forecasting or scenario analysis.

These are analytical recommendations based on historical project data, not evidence of management actions or an investment recommendation.

## SQL analysis and validation

| Script | Content |
|---|---|
| `00_Database_creation.sql` | Database creation |
| `01_staging_table.sql` | Staging table definition |
| `02_data_quality_validation.sql` | Source counts, duplicates, missing fields and format checks |
| `03_star_schema_modelling.sql` | Fiscal-year and line-item dimensions, financial fact table |
| `04_revenue_profitability_analysis.sql` | Revenue growth, profitability and cost variance |
| `05_working_capital_liquidity_analysis.sql` | Liquidity and cash conversion cycle |
| `06_cash_flow_capital_efficiency.sql` | FCF, cash flow, returns and DuPont decomposition |
| `07_final_financial_reconciliation.sql` | Income statement, balance sheet and cash flow checks |
| `08_master_kpi_view.sql` | Consolidated reporting view |

Validation results observed in the project:

- 683 staging records and 683 fact records.
- No duplicates at the tested company/year/line-item-key grain.
- No missing values or invalid formats in the fields tested.
- Zero reconciliation differences for PBT, PAT, balance sheet equation, cash movement and closing cash across the five years.
- DuPont-calculated ROE reconciles with direct ROE for FY2023–FY2026.

SQL techniques include joins, common table expressions, conditional aggregation, window functions, type conversion, views and reconciliation queries.

## Metric definitions and limitations

- Operating EBITDA = revenue from operations less operating expenses; other income is excluded.
- FCF = operating cash flow less cash purchases of property, plant, equipment and intangible assets.
- Cash conversion cycle = DSO + DIO − DPO. DIO and DPO use documented cost proxies rather than independently disclosed purchases.
- Quick ratio uses current assets less inventories, divided by current liabilities.
- Average opening and closing balances are used for the return ratios and working capital days where applicable. FY2022 metrics requiring FY2021 opening balances are left blank because that history is unavailable.
- Year-on-year growth is blank for the first year; FCF growth is also blank when the prior-year FCF is non-positive.
- The project uses originally reported historical figures in the working model; reconciliation and agreement across tools do not constitute an independent audit or verification against each annual report.

## Project files and how to explore

- **Excel:** [MSIL_FPA_Working_Model.xlsx](MSIL_FPA_Working_Model.xlsx)
- **Cleaned data:** [maruti_financials.csv](maruti_financials.csv)
- **SQL:** Nine numbered scripts listed above.
- **Database backup:** A local SQL dump was exported successfully and is retained outside this repository; restoration has not yet been tested.
- **Power BI:** Download [Maruti Suzuki - Financial Performance Dashboard.pbix](Maruti%20Suzuki%20-%20Financial%20Performance%20Dashboard.pbix) and open it in Power BI Desktop. If refresh reports a missing source, update the Excel source path in Power Query to the downloaded workbook.
- **Dashboard previews:** [Dashboard Screenshots](Dashboard%20Screenshots/)
- **Financial analysis report:** [Financial Analysis Report.pdf](Financial%20Analysis%20Report.pdf) — a six-page report of findings, management priorities and methodological limitations.

To recreate the SQL analysis using the scripts, create the database and staging table, import the cleaned CSV into the staging table, and run scripts 02–08 in order. Use a separate test instance or schema to avoid overwriting existing work. Do not rerun setup scripts against an already populated database without checking table state.

## Author

**Ramam Gupta**  
PGDM (Finance), Delhi School of Business

Focus areas: FP&A, corporate finance, financial statement analysis, SQL, Power BI and Excel.

*Independent educational portfolio project; not affiliated with Maruti Suzuki India Ltd.*
