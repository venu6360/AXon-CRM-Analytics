USE axon_crm;

-- ---------------------------------------------------------------------
-- A. OVERALL: all key KPIs in one result grid
-- ---------------------------------------------------------------------
-- Expected: 10,000 | 1,033 | 10.33% | $65,056,001.61 | 1.56 | 503.2 |
--           4,646 | 1,272 | $136,260,611.73 | 42.77% | 57.23% | $95,354 | 99.4 | $47,883,357.24
SELECT 'Lead' AS dashboard, 'Total Leads' AS kpi, FORMAT(COUNT(lead_id),0) AS sql_value FROM fact_lead
UNION ALL SELECT 'Lead', 'Converted Leads', FORMAT(SUM(is_converted),0) FROM fact_lead
UNION ALL SELECT 'Lead', 'Lead Conversion Rate', CONCAT(FORMAT(SUM(is_converted)/COUNT(lead_id)*100,2),'%') FROM fact_lead
UNION ALL SELECT 'Lead', 'Expected Revenue (Converted)', CONCAT('$',FORMAT(SUM(amount),2)) FROM fact_opportunity
  WHERE opportunity_id IN (SELECT DISTINCT conv_opp_id FROM fact_lead WHERE conv_opp_id IS NOT NULL)
UNION ALL SELECT 'Lead', 'Avg Lead Score', FORMAT(AVG(lead_score),2) FROM fact_lead
UNION ALL SELECT 'Lead', 'Avg Age of Open Leads (days)', FORMAT(AVG(CASE WHEN is_converted=0 THEN age_days END),1) FROM fact_lead
UNION ALL SELECT 'Opportunity', 'Total Opportunities', FORMAT(COUNT(*),0) FROM fact_opportunity
UNION ALL SELECT 'Opportunity', 'Active Opportunities', FORMAT(SUM(closed=0),0) FROM fact_opportunity
UNION ALL SELECT 'Opportunity', 'Total Won Revenue', CONCAT('$',FORMAT(SUM(CASE WHEN won=1 THEN amount END),2)) FROM fact_opportunity
UNION ALL SELECT 'Opportunity', 'Win Rate', CONCAT(FORMAT(SUM(won)/SUM(closed)*100,2),'%') FROM fact_opportunity
UNION ALL SELECT 'Opportunity', 'Loss Rate', CONCAT(FORMAT(SUM(closed=1 AND won=0)/SUM(closed)*100,2),'%') FROM fact_opportunity
UNION ALL SELECT 'Opportunity', 'Avg Deal Size (Won)', CONCAT('$',FORMAT(AVG(CASE WHEN won=1 THEN amount END),0)) FROM fact_opportunity
UNION ALL SELECT 'Opportunity', 'Avg Days to Close (Won)', FORMAT(AVG(CASE WHEN won=1 THEN days_to_close END),1) FROM fact_opportunity
UNION ALL SELECT 'Opportunity', 'Expected Pipeline Value', CONCAT('$',FORMAT(SUM(CASE WHEN closed=0 THEN expected_amount END),2)) FROM fact_opportunity;

-- ---------------------------------------------------------------------
-- B. FILTERED CHECK: lead KPIs with Lead Source = 'Website'
-- Set the same filter on the dashboard and compare.
-- Expected: 2195 leads, 506 converted, 23.05 %
-- ---------------------------------------------------------------------
SELECT COUNT(lead_id) AS total_leads,
       SUM(is_converted) AS converted_leads,
       ROUND(SUM(is_converted) / COUNT(lead_id) * 100, 2) AS lead_conversion_rate_pct,
       COUNT(DISTINCT conv_account_id) AS converted_accounts,
       COUNT(DISTINCT conv_opp_id) AS converted_opportunities,
       ROUND(AVG(lead_score), 2) AS avg_lead_score,
       ROUND(AVG(CASE WHEN is_converted = 0 THEN age_days END), 1) AS avg_age_open_leads
FROM fact_lead
WHERE lead_source = 'Website';

SELECT SUM(amount) AS expected_revenue_converted
FROM fact_opportunity
WHERE opportunity_id IN (SELECT DISTINCT conv_opp_id FROM fact_lead
                         WHERE lead_source = 'Website' AND conv_opp_id IS NOT NULL);

-- ---------------------------------------------------------------------
-- C. FILTERED CHECK: opportunity KPIs with close date in 2021
-- Set Close Year = 2021 on the dashboard and compare.
-- Expected: 1381 deals, $41,488,036.91 won revenue, 45.94 % win rate
-- ---------------------------------------------------------------------
SELECT COUNT(opportunity_id) AS total_opportunities,
       SUM(stage_group NOT IN ('Won', 'Lost')) AS active_opportunities,
       SUM(CASE WHEN won = 1 THEN amount END) AS total_won_revenue,
       ROUND(SUM(won) / SUM(closed) * 100, 2) AS win_rate_pct,
       ROUND(SUM(closed = 1 AND won = 0) / SUM(closed) * 100, 2) AS loss_rate_pct,
       ROUND(SUM(won) / COUNT(opportunity_id) * 100, 2) AS opp_conversion_rate_pct,
       SUM(CASE WHEN stage_group NOT IN ('Won', 'Lost') THEN expected_amount END) AS expected_pipeline_value,
       ROUND(AVG(CASE WHEN won = 1 THEN amount END), 2) AS avg_deal_size_won,
       ROUND(AVG(CASE WHEN won = 1 THEN days_to_close END), 1) AS avg_days_to_close_won
FROM fact_opportunity
WHERE close_date BETWEEN '2021-01-01' AND '2021-12-31';