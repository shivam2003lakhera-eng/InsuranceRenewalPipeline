-- ============================================================================
-- Insurance Renewal Data Pipeline - Reporting Star Schema & Analytics
-- Database: insurance_reporting_db
-- Technology: MySQL 8.0+ / MariaDB 10.5+
-- Star Schema:
--   - Dimensions: dim_client, dim_policy
--   - Fact Table: fact_payment
--   - Supporting Tables:
--       * renewal_risk_analysis
--       * monthly_premium_summary
--       * data_quality_audit
--       * etl_pipeline_log
-- ============================================================================

CREATE DATABASE IF NOT EXISTS insurance_reporting_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE insurance_reporting_db;

-- ----------------------------------------------------------------------------
-- Dimension: dim_client
-- Enriched with age, tenure, and standardized contact details
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_client (
    client_key INT AUTO_INCREMENT PRIMARY KEY,
    client_id INT NOT NULL UNIQUE,          -- Natural key from operational DB
    client_name VARCHAR(100) NOT NULL,
    dob DATE NULL,
    age INT NULL,
    mobile_no VARCHAR(20) NULL,
    email VARCHAR(100) NULL,
    address VARCHAR(255) NULL,
    city VARCHAR(50) NULL,
    join_date DATE NULL,
    tenure_months INT DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    etl_loaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_dim_client_id (client_id),
    INDEX idx_dim_client_status (status),
    INDEX idx_dim_client_city (city)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Dimension: dim_policy
-- Enriched with renewal lineage, days-to-expiry flags, and cycle count
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS dim_policy (
    policy_key INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT NOT NULL UNIQUE,          -- Natural key from operational DB
    policy_number VARCHAR(50) NOT NULL,
    client_id INT NOT NULL,
    policy_type VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    premium_amount DECIMAL(12, 2) NOT NULL,
    premium_frequency VARCHAR(20) NOT NULL,
    policy_status VARCHAR(25) NOT NULL,
    parent_policy_id INT NULL,
    renewal_cycle INT DEFAULT 0,            -- 0=original, 1=1st renewal, etc.
    days_to_expiry INT NULL,
    is_expiring_30_days BOOLEAN DEFAULT FALSE,
    is_expired BOOLEAN DEFAULT FALSE,
    etl_loaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_dim_policy_id (policy_id),
    INDEX idx_dim_policy_number (policy_number),
    INDEX idx_dim_policy_status (policy_status),
    INDEX idx_dim_policy_expiry (expiry_date),
    INDEX idx_dim_policy_expiring (is_expiring_30_days),
    INDEX idx_dim_policy_expired (is_expired)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Fact Table: fact_payment
-- Grain: One record per financial payment transaction
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS fact_payment (
    payment_key INT AUTO_INCREMENT PRIMARY KEY,
    payment_id INT NOT NULL UNIQUE,         -- Natural key from operational DB
    client_key INT NOT NULL,
    policy_key INT NOT NULL,
    client_id INT NOT NULL,
    policy_id INT NOT NULL,
    payment_date DATE NOT NULL,
    payment_year INT NOT NULL,
    payment_month INT NOT NULL,
    payment_amount DECIMAL(12, 2) NOT NULL,
    payment_mode VARCHAR(30) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    remark VARCHAR(255) NULL,
    transaction_ref VARCHAR(100) NULL,
    is_valid_collection BOOLEAN DEFAULT TRUE, -- FALSE for VOID, REVERSED, FAILED
    etl_loaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_fact_client FOREIGN KEY (client_key)
        REFERENCES dim_client (client_key)
        ON UPDATE CASCADE,
    CONSTRAINT fk_fact_policy FOREIGN KEY (policy_key)
        REFERENCES dim_policy (policy_key)
        ON UPDATE CASCADE,
    INDEX idx_fact_payment_date (payment_date),
    INDEX idx_fact_year_month (payment_year, payment_month),
    INDEX idx_fact_status (payment_status),
    INDEX idx_fact_valid (is_valid_collection)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Supporting Table: renewal_risk_analysis
-- Automated risk scoring based on payment timeliness, term left, policy age
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS renewal_risk_analysis (
    risk_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT NOT NULL UNIQUE,
    policy_number VARCHAR(50) NOT NULL,
    client_id INT NOT NULL,
    client_name VARCHAR(100) NOT NULL,
    policy_type VARCHAR(50) NOT NULL,
    expiry_date DATE NOT NULL,
    days_until_expiry INT NOT NULL,
    payment_compliance_ratio DECIMAL(5, 2) NOT NULL DEFAULT 100.00,
    missed_payments_count INT NOT NULL DEFAULT 0,
    risk_score DECIMAL(5, 2) NOT NULL,      -- 0 to 100 (higher = greater lapse risk)
    risk_level VARCHAR(20) NOT NULL,        -- 'LOW', 'MEDIUM', 'HIGH', 'CRITICAL'
    risk_factors TEXT NULL,
    recommended_action TEXT NULL,
    assessed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_risk_level (risk_level),
    INDEX idx_risk_score (risk_score),
    INDEX idx_risk_days (days_until_expiry)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Supporting Table: monthly_premium_summary
-- Aggregated monthly premium collections for trend and revenue analysis
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS monthly_premium_summary (
    summary_id INT AUTO_INCREMENT PRIMARY KEY,
    year_num INT NOT NULL,
    month_num INT NOT NULL,
    month_name VARCHAR(20) NOT NULL,
    total_collected DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
    total_payments_count INT NOT NULL DEFAULT 0,
    void_reversed_count INT NOT NULL DEFAULT 0,
    void_reversed_amount DECIMAL(14, 2) NOT NULL DEFAULT 0.00,
    active_policies_count INT NOT NULL DEFAULT 0,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uk_summary_year_month UNIQUE (year_num, month_num),
    INDEX idx_summary_year (year_num)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Supporting Table: data_quality_audit
-- Audit trail of accepted, rejected, and warned records during ETL runs
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS data_quality_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    execution_id VARCHAR(64) NOT NULL,
    check_category VARCHAR(50) NOT NULL,    -- 'MISSING_DATA', 'DUPLICATE', 'RELATIONSHIP', 'DATE_LOGIC', 'AMOUNT_VALIDATION'
    table_name VARCHAR(50) NOT NULL,
    record_id VARCHAR(50) NULL,
    field_name VARCHAR(50) NULL,
    status VARCHAR(20) NOT NULL,            -- 'ACCEPTED', 'REJECTED', 'WARNING'
    rejection_reason TEXT NOT NULL,
    detected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_audit_exec (execution_id),
    INDEX idx_audit_status (status),
    INDEX idx_audit_table (table_name)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Supporting Table: etl_pipeline_log
-- Pipeline execution telemetry and audit log
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS etl_pipeline_log (
    execution_id VARCHAR(64) PRIMARY KEY,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP NULL,
    duration_seconds DECIMAL(8, 2) NULL,
    extracted_clients INT DEFAULT 0,
    extracted_policies INT DEFAULT 0,
    extracted_payments INT DEFAULT 0,
    accepted_records INT DEFAULT 0,
    rejected_records INT DEFAULT 0,
    loaded_records INT DEFAULT 0,
    status VARCHAR(30) NOT NULL,            -- 'RUNNING', 'SUCCESS', 'COMPLETED_WITH_ISSUES', 'FAILED'
    error_message TEXT NULL,
    log_details TEXT NULL,
    INDEX idx_pipeline_status (status),
    INDEX idx_pipeline_time (start_time)
) ENGINE=InnoDB;
