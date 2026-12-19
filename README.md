# AXon CRM Analytics

End-to-end CRM analytics project built on a Salesforce export for **AXon CRM**. The project covers data cleaning, a MySQL data model, KPI validation, and interactive dashboards in **Excel, Power BI and Tableau**, with a final presentation.

**Author:** Venugopal Rao M | **Program:** ExcelR Capstone | **Data period:** 2013 to 2021

---

## 1. Business questions

1. How well are leads turning into customers?
2. How is the sales pipeline performing (volume, win rate, revenue)?
3. Which lead sources, industries and regions win the most?
4. Why are deals lost, and how much pipeline is still open?

## 2. Tools

| Area | Tool |
|---|---|
| Cleaning | Excel, Power Query (US locale, File Origin 1252) |
| Database | MySQL (`axon_crm`) |
| Dashboards | Power BI (Power Pivot model, DAX), Tableau, Excel pivot tables and slicers |
| Presentation | PowerPoint |

## 3. Repository structure

```
AXon-CRM-Analytics/
├── README.md
├── data/
│   ├── raw/          Original Salesforce CSV exports
│   └── cleaned/      Account, Lead, Opportunity, Opportunity_Product, User (_Clean.xlsx)
├── sql/
│   ├── 1_creating_tables.sql
│   ├── 2_load_data.sql
│   ├── 3_etl_validation.sql
│   ├── 4_kpi_queries.sql
│   └── 5_qa_queries.sql
├── excel/
│   ├── CRM_Lead_Analytics_Excel.xlsx
│   └── Opportunity_Dashboard_Excel.xlsx
├── powerbi/
│   ├── AXon_Lead_Analytics_dashboard.pbix
│   └── CRM_Opportunity_Analytics_Dashboard.pbix
├── tableau/
│   ├── CRM_Analytics_Final.twbx
│   └── Tableau_Lead_Analytics.twbx
├── presentation/
│   └── CRM_Presentation.pptx
└── screenshots/
```

## 4. Source data

| Table | Rows | Description |
|---|---|---|
| Account | 3,052 | Customer accounts (industry, billing country, region) |
| Lead | 10,000 | Leads with source, status, score and conversion flag |
| Opportunity | 4,646 | Sales opportunities (stage, amount, close date, owner) |
| Opportunity_Product | 10,000 | Product line items per opportunity |
| User | 98 | Sales users and owners |
| country_region_map | 159 | Country to region lookup |

## 5. Data cleaning

Each cleaned file has a **Cleaning_Log** sheet that records every change. No rows were deleted.

- Removed empty and constant columns.
- Trimmed text and fixed typos (for example `Advertisment` to `Advertisement`, `Trades Show` to `Trade Show`, `UNTIED STATES` to `UNITED STATES`, `SIEZED` to `SEIZED`).
- Standardised category names (for example `State & Local` to `State and Local`).
- Corrected types: IDs kept as **text**, dates as dates, money as numbers (the `$` sign removed and bracketed negatives turned into negative numbers).
- Multi-select fields use `;` as the delimiter.
- Blank values were **left blank**, not invented.
- Duplicates were checked and flagged, not deleted.

## 6. Data model

Star-style model in MySQL (`sql/1_creating_tables.sql`):

- **Dimensions:** `dim_user`, `dim_account`
- **Facts:** `fact_lead`, `fact_opportunity`, `fact_opp_product`

Relationships: `fact_opportunity.account_id` to `dim_account`, `fact_opportunity.owner_id` to `dim_user`, `fact_opp_product.opportunity_id` to `fact_opportunity`, and `fact_lead.conv_opp_id` to `fact_opportunity`.

> Opportunity **Amount repeats across product lines**, so product lines are never joined to the opportunity before summing revenue.

## 7. How to run the SQL

Run the files in order:

1. `1_creating_tables.sql` creates the database and tables.
2. `2_load_data.sql` loads the cleaned CSVs. **Edit the file paths** (`C:/Capstone/Clean/...`) to match your machine, and enable `LOCAL INFILE`.
3. `3_etl_validation.sql` checks row counts, keys and known data issues against expected values.
4. `4_kpi_queries.sql` calculates every dashboard KPI.
5. `5_qa_queries.sql` compares the dashboard with filtered SQL results (Lead Source = Website, Close Year = 2021).

## 8. Key KPIs

### Lead dashboard

| KPI | Value |
|---|---|
| Total leads | 10,000 |
| Converted leads | 1,033 |
| Lead conversion rate | 10.33% |
| Converted accounts | 699 |
| Converted opportunities | 375 |
| Expected revenue (converted) | $65.06M |
| Average lead score | 1.56 |
| Average age of open leads | 503.2 days (as of 31 Dec 2021) |

### Opportunity dashboard

| KPI | Value |
|---|---|
| Total opportunities | 4,646 |
| Won / Lost / Open | 1,443 / 1,931 / 1,272 |
| Total won revenue | $136,260,611.73 |
| Win rate | 42.77% (Won ÷ Won + Lost) |
| Loss rate | 57.23% |
| Opportunity conversion rate | 31.06% (Won ÷ all opportunities) |
| Expected pipeline value | $47,883,357.24 |
| Open pipeline (unweighted) | $247,484,943.74 |
| Average deal size (won) | $95,354 |

## 9. Dashboards

| Dashboard | Tool | File |
|---|---|---|
| Lead analytics | Power BI | `powerbi/AXon_Lead_Analytics_dashboard.pbix` |
| Opportunity analytics (2 pages) | Power BI | `powerbi/CRM_Opportunity_Analytics_Dashboard.pbix` |
| Lead and opportunity | Excel | `excel/` |
| CRM analytics | Tableau | `tableau/` |

**Opportunity dashboard charts:** Opportunities by Stage, Opportunities Created Over Time, Won Revenue by Close Year, Won Revenue by Industry, Closed Lost by Reason, Open Pipeline by Forecast Category, Won Revenue by Region, Win Rate by Lead Source.

### Dashboard previews

**Lead Analytics Dashboard (Power BI)**

![Lead Analytics Dashboard](screenshots/lead_dashboard.png)

**Opportunity Analytics Dashboard (Power BI)**

![Opportunity Analytics Dashboard](screenshots/opportunity_dashboard.png)

## 10. Key findings

- **2020 and 2021 drove the revenue:** $45.5M and $41.5M won revenue. Opportunity creation peaked in 2020 (1,135).
- **North America is about 83% of won revenue** ($112.5M).
- **Military is the top revenue industry** ($41M) but wins only 27.3% of its closed deals, while State and Local wins 52.8%.
- **Almost half of lost deals** (46%) are "Non Responsive" or "Duplicate opportunity", which points to follow-up gaps and CRM data quality.
- **Most of the open pipeline is early stage:** $216.7M of $247.5M is in the "Pipeline" forecast category.
- **Inside Sales wins 53.7%** of its closed deals and Field Sales 45.2%, while **Trade Shows win only 26.7%**.

## 11. Known data issues

Reported, not deleted:

| Issue | Count |
|---|---|
| Opportunities whose account is missing from the Account table | 123 |
| Blank opportunity amounts | 474 (14 on won deals) |
| Close date earlier than created date | 292 (244 won) in the SQL check, which also counts same-day closes |
| Close dates after 2022 / in 2011 | 13 / 7 |
| Converted leads whose account is missing | 12 |
| Converted leads sharing an opportunity | 411 leads share 375 opportunities |
| Leads with Status = Converted vs converted flag | 907 vs 1,033 (the flag is used) |
| Opportunities with blank Opportunity Type | 4,555 |
| Leads with a blank lead score | 9,397 (ignored, not treated as 0) |

**Definition note:** "Average Days to Close" is calculated in `4_kpi_queries.sql` over won deals and **keeps the negative values**. A dashboard measure that excludes bad-date deals, or uses the median, will show a different number.

## 12. Privacy note

The User table contains personal fields (name, street, email settings). Remove or anonymise them before sharing publicly, and keep personal names off any public dashboard.

## 13. Acknowledgements

Dataset and reference dashboard provided by the ExcelR capstone coordinator.
