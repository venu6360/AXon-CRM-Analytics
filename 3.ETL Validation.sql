USE axon_crm;

SELECT 'Rows: dim_user' AS check_name, FORMAT(COUNT(*),0) AS sql_result, '98' AS expected FROM dim_user
UNION ALL SELECT 'Rows: dim_account', FORMAT(COUNT(*),0), '3,052' FROM dim_account
UNION ALL SELECT 'Rows: fact_lead', FORMAT(COUNT(*),0), '10,000' FROM fact_lead
UNION ALL SELECT 'Rows: fact_opportunity', FORMAT(COUNT(*),0), '4,646' FROM fact_opportunity
UNION ALL SELECT 'Rows: fact_opp_product', FORMAT(COUNT(*),0), '10,000' FROM fact_opp_product
UNION ALL SELECT 'Duplicate keys (all tables)',
  FORMAT((SELECT COUNT(*) - COUNT(DISTINCT user_id) FROM dim_user)
       + (SELECT COUNT(*) - COUNT(DISTINCT account_id) FROM dim_account)
       + (SELECT COUNT(*) - COUNT(DISTINCT lead_id) FROM fact_lead)
       + (SELECT COUNT(*) - COUNT(DISTINCT opportunity_id) FROM fact_opportunity)
       + (SELECT COUNT(*) - COUNT(DISTINCT line_item_id) FROM fact_opp_product), 0), '0'
UNION ALL SELECT 'Deals without an account (kept, flagged)', FORMAT(COUNT(*),0), '123'
  FROM fact_opportunity o LEFT JOIN dim_account a ON o.account_id = a.account_id
  WHERE a.account_id IS NULL
UNION ALL SELECT 'Blank deal amounts (kept as NULL)', FORMAT(SUM(amount IS NULL),0), '474'
  FROM fact_opportunity
UNION ALL SELECT 'Won deals closed before created', FORMAT(COUNT(*),0), '244'
  FROM fact_opportunity WHERE won = 1 AND close_date < created_date
UNION ALL SELECT 'Total won revenue', FORMAT(SUM(amount),2), '136,260,611.73'
  FROM fact_opportunity WHERE won = 1;

-- ---------------------------------------------------------------------
-- B. DETAIL CHECKS
-- ---------------------------------------------------------------------

-- B1. Duplicate keys per table (each row must show 0)
SELECT 'dim_user' AS tbl, COUNT(*) - COUNT(DISTINCT user_id) AS dup_keys FROM dim_user
UNION ALL SELECT 'dim_account', COUNT(*) - COUNT(DISTINCT account_id) FROM dim_account
UNION ALL SELECT 'fact_lead', COUNT(*) - COUNT(DISTINCT lead_id) FROM fact_lead
UNION ALL SELECT 'fact_opportunity', COUNT(*) - COUNT(DISTINCT opportunity_id) FROM fact_opportunity
UNION ALL SELECT 'fact_opp_product', COUNT(*) - COUNT(DISTINCT line_item_id) FROM fact_opp_product;

-- B2. Orphan keys
-- Opportunities with an account that is not in dim_account: expected 123 (kept and flagged)
SELECT COUNT(*) AS opps_without_account
FROM fact_opportunity o LEFT JOIN dim_account a ON o.account_id = a.account_id
WHERE a.account_id IS NULL;

-- Opportunities with an owner that is not in dim_user: expected 0
SELECT COUNT(*) AS opps_without_owner
FROM fact_opportunity o LEFT JOIN dim_user u ON o.owner_id = u.user_id
WHERE u.user_id IS NULL;

-- Product lines with no opportunity: expected 0
SELECT COUNT(*) AS lines_without_opp
FROM fact_opp_product p LEFT JOIN fact_opportunity o ON p.opportunity_id = o.opportunity_id
WHERE o.opportunity_id IS NULL;

-- Converted leads whose account is not in dim_account: expected 12 (known gap, reported)
SELECT COUNT(*) AS conv_account_missing
FROM fact_lead l LEFT JOIN dim_account a ON l.conv_account_id = a.account_id
WHERE l.conv_account_id IS NOT NULL AND a.account_id IS NULL;

-- Converted leads whose opportunity is not in fact_opportunity: expected 0
SELECT COUNT(*) AS conv_opp_missing
FROM fact_lead l LEFT JOIN fact_opportunity o ON l.conv_opp_id = o.opportunity_id
WHERE l.conv_opp_id IS NOT NULL AND o.opportunity_id IS NULL;

-- B3. Won revenue matches Excel: expected 136260611.73
SELECT SUM(amount) AS won_revenue FROM fact_opportunity WHERE won = 1;

-- B4. Blank (NULL) checks
-- Expected: blank_amount 474, blank_amount_won 14, blank_expected 624
SELECT SUM(amount IS NULL) AS blank_amount,
       SUM(amount IS NULL AND won = 1) AS blank_amount_won,
       SUM(expected_amount IS NULL) AS blank_expected
FROM fact_opportunity;

-- Expected: scored_leads 603, converted_flag 1033
SELECT COUNT(lead_score) AS scored_leads, SUM(is_converted) AS converted_flag FROM fact_lead;

-- Expected: rows_with_opp 411, distinct_opps 375
SELECT COUNT(conv_opp_id) AS rows_with_opp, COUNT(DISTINCT conv_opp_id) AS distinct_opps FROM fact_lead;

-- B5. Business rules (each must show 0)
SELECT COUNT(*) AS stage_group_blank FROM fact_opportunity WHERE stage_group IS NULL;
SELECT COUNT(*) AS won_but_not_closed FROM fact_opportunity WHERE won = 1 AND closed = 0;
SELECT COUNT(*) AS won_prob_not_100 FROM fact_opportunity WHERE won = 1 AND probability <> 100;
SELECT COUNT(*) AS expected_amount_mismatch
FROM fact_opportunity
WHERE amount IS NOT NULL AND expected_amount IS NOT NULL
  AND ABS(expected_amount - amount * probability / 100) > 0.01;

-- B6. Date logic (known data problems: report them, do not delete rows)
-- Close date before created date: expected 292 (244 of them are won deals)
SELECT COUNT(*) AS close_before_created,
       SUM(won = 1) AS won_close_before_created
FROM fact_opportunity
WHERE close_date < created_date;

-- Close date after 2022: expected 13. Close date in 2011: expected 7
SELECT SUM(YEAR(close_date) > 2022) AS close_after_2022,
       SUM(YEAR(close_date) = 2011) AS close_in_2011
FROM fact_opportunity;