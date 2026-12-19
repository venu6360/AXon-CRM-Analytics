USE axon_crm;

LOAD DATA LOCAL INFILE 'C:/Capstone/Clean/dim_user.csv.csv'
INTO TABLE dim_user
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(user_id, full_name, active, @city, @country, @department)
SET city = NULLIF(@city, ''), country = NULLIF(@country, ''), department = NULLIF(@department, '');

LOAD DATA LOCAL INFILE 'C:/Capstone/Clean/dim_account.csv.csv'
INTO TABLE dim_account
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(account_id, account_name, @account_type, @industry, @billing_city, @billing_state, billing_country, region, @account_rating)
SET account_type = NULLIF(@account_type, ''), industry = NULLIF(@industry, ''), billing_city = NULLIF(@billing_city, ''),
    billing_state = NULLIF(@billing_state, ''), account_rating = NULLIF(@account_rating, '');

LOAD DATA LOCAL INFILE 'C:/Capstone/Clean/fact_lead.csv.csv'
INTO TABLE fact_lead
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(lead_id, @lead_source, @status, @industry, @country, is_converted, @conv_account_id, @conv_opp_id, @lead_score, created_date, age_days)
SET lead_source = NULLIF(@lead_source, ''), status = NULLIF(@status, ''), industry = NULLIF(@industry, ''), country = NULLIF(@country, ''),
    conv_account_id = NULLIF(@conv_account_id, ''), conv_opp_id = NULLIF(@conv_opp_id, ''), lead_score = NULLIF(@lead_score, '');

LOAD DATA LOCAL INFILE 'C:/Capstone/Clean/fact_opportunity.csv.csv'
INTO TABLE fact_opportunity
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(opportunity_id, account_id, owner_id, stage, stage_group, @amount, @expected_amount, @probability, won, closed, @closed_lost_reason,
 created_date, close_date, days_to_close, @opportunity_type, @forecast_category, created_by_lead_conversion, @industry, @lead_source)
SET amount = NULLIF(@amount, ''), expected_amount = NULLIF(@expected_amount, ''), probability = NULLIF(@probability, ''),
    closed_lost_reason = NULLIF(@closed_lost_reason, ''), opportunity_type = NULLIF(@opportunity_type, ''),
    forecast_category = NULLIF(@forecast_category, ''), industry = NULLIF(@industry, ''), lead_source = NULLIF(@lead_source, '');

LOAD DATA LOCAL INFILE 'C:/Capstone/Clean/fact_opp_product.csv.csv'
INTO TABLE fact_opp_product
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(line_item_id, opportunity_id, @product_name, @product_code, @quantity, @list_price, @sales_price, @discount, @total_price)
SET product_name = NULLIF(@product_name, ''), product_code = NULLIF(@product_code, ''), quantity = NULLIF(@quantity, ''),
    list_price = NULLIF(@list_price, ''), sales_price = NULLIF(@sales_price, ''), discount = NULLIF(@discount, ''),
    total_price = NULLIF(@total_price, '');