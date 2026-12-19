CREATE DATABASE IF NOT EXISTS axon_crm;
USE axon_crm;

-- DIMENSIONS FIRST
CREATE TABLE dim_user (
    user_id        VARCHAR(18)  NOT NULL,
    full_name      VARCHAR(100),
    active         TINYINT,
    city           VARCHAR(100),
    country        VARCHAR(100),
    department     VARCHAR(100),
    PRIMARY KEY (user_id)
);

CREATE TABLE dim_account (
    account_id       VARCHAR(18)  NOT NULL,
    account_name     VARCHAR(255),
    account_type     VARCHAR(50),
    industry         VARCHAR(100),
    billing_city     VARCHAR(100),
    billing_state    VARCHAR(100),
    billing_country  VARCHAR(100),
    region           VARCHAR(50),
    account_rating   VARCHAR(20),
    PRIMARY KEY (account_id)
);

-- FACTS
CREATE TABLE fact_lead (
    lead_id          VARCHAR(18)  NOT NULL,
    lead_source      VARCHAR(50),
    status           VARCHAR(30),
    industry         VARCHAR(100),
    country          VARCHAR(100),
    is_converted     TINYINT,
    conv_account_id  VARCHAR(18),
    conv_opp_id      VARCHAR(18),
    lead_score       DECIMAL(10,2),
    created_date     DATETIME,
    age_days         INT,
    PRIMARY KEY (lead_id),
    INDEX idx_lead_conv_opp (conv_opp_id),
    INDEX idx_lead_conv_acc (conv_account_id)
);

CREATE TABLE fact_opportunity (
    opportunity_id              VARCHAR(18)  NOT NULL,
    account_id                  VARCHAR(18),
    owner_id                    VARCHAR(18),
    stage                       VARCHAR(60),
    stage_group                 VARCHAR(20),
    amount                      DECIMAL(15,2),
    expected_amount             DECIMAL(15,2),
    probability                 DECIMAL(5,2),
    won                         TINYINT,
    closed                      TINYINT,
    closed_lost_reason          VARCHAR(100),
    created_date                DATETIME,
    close_date                  DATE,
    days_to_close               INT,
    opportunity_type            VARCHAR(60),
    forecast_category           VARCHAR(30),
    created_by_lead_conversion  TINYINT,
    industry                    VARCHAR(100),
    lead_source                 VARCHAR(50),
    PRIMARY KEY (opportunity_id),
    INDEX idx_opp_account (account_id),
    INDEX idx_opp_owner (owner_id)
);

CREATE TABLE fact_opp_product (
    line_item_id     VARCHAR(18)  NOT NULL,
    opportunity_id   VARCHAR(18),
    product_name     VARCHAR(100),
    product_code     VARCHAR(50),
    quantity         DECIMAL(10,2),
    list_price       DECIMAL(15,2),
    sales_price      DECIMAL(15,2),
    discount         DECIMAL(10,2),
    total_price      DECIMAL(15,2),
    PRIMARY KEY (line_item_id),
    INDEX idx_prod_opp (opportunity_id)
);