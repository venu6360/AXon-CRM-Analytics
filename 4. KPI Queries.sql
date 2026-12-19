USE axon_crm;

-- ============ LEAD KPIs (table: fact_lead) ============

-- L1 Total Leads (expect 10000)
SELECT COUNT(lead_id) AS total_leads FROM fact_lead;

-- L2 Converted Leads (expect 1033)
-- Use the converted flag. Status = 'Converted' gives only 907.
SELECT COUNT(lead_id) AS converted_leads FROM fact_lead WHERE is_converted = 1;

-- L3 Lead Conversion Rate % (expect 10.33)
SELECT ROUND(SUM(is_converted) / COUNT(lead_id) * 100, 2) AS lead_conversion_rate_pct
FROM fact_lead;

-- L4 Converted Accounts (expect 699)
SELECT COUNT(DISTINCT conv_account_id) AS converted_accounts FROM fact_lead;

-- L5 Converted Opportunities (expect 375)
-- Use DISTINCT: 411 converted leads share 375 deals.
SELECT COUNT(DISTINCT conv_opp_id) AS converted_opportunities FROM fact_lead;

-- L6 Expected Revenue (Converted) (expect 65056001.61, that is $65.06M)
SELECT SUM(amount) AS expected_revenue_converted
FROM fact_opportunity
WHERE opportunity_id IN (SELECT DISTINCT conv_opp_id FROM fact_lead WHERE conv_opp_id IS NOT NULL);

-- L7 Avg Lead Score (expect 1.56)
-- Blank scores are NULL and ignored. Do not treat them as 0 (that gives 0.09).
SELECT ROUND(AVG(lead_score), 2) AS avg_lead_score
FROM fact_lead WHERE lead_score IS NOT NULL;

-- L8 Avg Age of Open Leads in days, as of 31-Dec-2021 (expect 503.2)
SELECT ROUND(AVG(age_days), 1) AS avg_age_open_leads
FROM fact_lead WHERE is_converted = 0;


-- ============ OPPORTUNITY KPIs (table: fact_opportunity) ============

-- O1 Total Opportunities (expect 4646)
SELECT COUNT(opportunity_id) AS total_opportunities FROM fact_opportunity;

-- O2 Active (Open) Opportunities (expect 1272)
SELECT COUNT(opportunity_id) AS active_opportunities
FROM fact_opportunity WHERE stage_group NOT IN ('Won', 'Lost');

-- O3 Total Won Revenue (expect 136260611.73, that is $136.26M)
SELECT SUM(amount) AS total_won_revenue FROM fact_opportunity WHERE won = 1;

-- O4 Win Rate % (expect 42.77). Only CLOSED deals in the bottom.
SELECT ROUND(SUM(won) / SUM(closed) * 100, 2) AS win_rate_pct FROM fact_opportunity;

-- O5 Loss Rate % (expect 57.23). Win Rate + Loss Rate = 100.
SELECT ROUND(SUM(closed = 1 AND won = 0) / SUM(closed) * 100, 2) AS loss_rate_pct
FROM fact_opportunity;

-- O6 Opportunity Conversion Rate % (expect 31.06). Bottom is ALL opportunities.
SELECT ROUND(SUM(won) / COUNT(opportunity_id) * 100, 2) AS opp_conversion_rate_pct
FROM fact_opportunity;

-- O7 Expected Pipeline Value (expect 47883357.24, that is $47.88M)
SELECT SUM(expected_amount) AS expected_pipeline_value
FROM fact_opportunity WHERE stage_group NOT IN ('Won', 'Lost');

-- O8 Avg Deal Size (Won) (expect 95353.82). AVG ignores the 14 blank amounts.
SELECT ROUND(AVG(amount), 2) AS avg_deal_size_won FROM fact_opportunity WHERE won = 1;

-- O9 Avg Days to Close (Won) (expect 99.4). The 244 negative values are kept.
SELECT ROUND(AVG(days_to_close), 1) AS avg_days_to_close_won
FROM fact_opportunity WHERE won = 1;

-- O10 Expected vs Forecast trend: open deals by close month
SELECT DATE_FORMAT(close_date, '%Y-%m') AS close_month,
       SUM(expected_amount) AS expected_pipeline,
       SUM(amount) AS unweighted_pipeline
FROM fact_opportunity
WHERE closed = 0
GROUP BY close_month ORDER BY close_month;
-- Total check (expect 47883357.24 weighted and 247484943.74 unweighted)
SELECT SUM(expected_amount) AS weighted, SUM(amount) AS unweighted
FROM fact_opportunity WHERE closed = 0;

-- O11 Active vs Total Opportunities trend: by created month
SELECT DATE_FORMAT(created_date, '%Y-%m') AS created_month,
       SUM(closed = 0) AS active_opps,
       COUNT(*) AS total_opps
FROM fact_opportunity
GROUP BY created_month ORDER BY created_month;
-- Total check (expect 1272 and 4646)
SELECT SUM(closed = 0) AS active_opps, COUNT(*) AS total_opps FROM fact_opportunity;

-- O12 Closed Won vs Total Opportunities trend: by close month
SELECT DATE_FORMAT(close_date, '%Y-%m') AS close_month,
       SUM(won) AS won_opps,
       COUNT(*) AS total_opps
FROM fact_opportunity
GROUP BY close_month ORDER BY close_month;
-- Year check (expect 2020 = 445 won, 2021 = 294 won)
SELECT YEAR(close_date) AS close_year, SUM(won) AS won_opps
FROM fact_opportunity
WHERE YEAR(close_date) IN (2020, 2021)
GROUP BY close_year ORDER BY close_year;

-- O13 Win Rate over time: by close month, closed deals only
SELECT DATE_FORMAT(close_date, '%Y-%m') AS close_month,
       ROUND(SUM(won) / SUM(closed) * 100, 1) AS win_rate_pct
FROM fact_opportunity
WHERE closed = 1
GROUP BY close_month ORDER BY close_month;
-- Year check (expect 2020 = 42.0, 2021 = 45.9)
SELECT YEAR(close_date) AS close_year,
       ROUND(SUM(won) / SUM(closed) * 100, 1) AS win_rate_pct
FROM fact_opportunity
WHERE closed = 1 AND YEAR(close_date) IN (2020, 2021)
GROUP BY close_year ORDER BY close_year;

-- O14 Expected Amount by Opportunity Type (open deals). Blank type = 'Unspecified'.
-- The total of this table equals O7 (47883357.24).
SELECT COALESCE(opportunity_type, 'Unspecified') AS opp_type,
       SUM(expected_amount) AS expected_amount
FROM fact_opportunity
WHERE closed = 0
GROUP BY opp_type ORDER BY expected_amount DESC;
-- Blank type check (expect 4555 blank out of 4646)
SELECT SUM(opportunity_type IS NULL) AS blank_type, COUNT(*) AS total FROM fact_opportunity;

-- O15 Opportunities by Industry. Blank industry = 'Unknown'.
-- Uses the industry column inside fact_opportunity.
-- Expect: Biopharma/Pharmaceuticals = 1143 (top), Unknown = 321
SELECT COALESCE(industry, 'Unknown') AS industry_name,
       COUNT(opportunity_id) AS total_opportunities
FROM fact_opportunity
GROUP BY industry_name ORDER BY total_opportunities DESC;