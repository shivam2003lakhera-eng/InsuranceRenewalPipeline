-- ============================================================================
-- Insurance Renewal Data Pipeline - Verification & Analytics Queries
-- Used by: Java ReportsServlet, RenewalAnalyticsServlet, and Data Quality Audits
-- Database: insurance_reporting_db
-- ============================================================================

USE insurance_reporting_db;

-- 1. Monthly Premium Collections Trend
SELECT
    year_num,
    month_name,
    total_collected,
    total_payments_count,
    void_reversed_count,
    void_reversed_amount
FROM monthly_premium_summary
ORDER BY year_num DESC, month_num DESC;

-- 2. Renewal Risk Distribution (Summary Counts)
SELECT
    risk_level,
    COUNT(*) AS policy_count,
    ROUND(AVG(risk_score), 2) AS avg_risk_score,
    SUM(CASE WHEN days_until_expiry <= 30 THEN 1 ELSE 0 END) AS expiring_soon_count
FROM renewal_risk_analysis
GROUP BY risk_level
ORDER BY FIELD(risk_level, 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW');

-- 3. High and Critical Renewal Risk Policies Requiring Action
SELECT
    policy_number,
    client_name,
    policy_type,
    expiry_date,
    days_until_expiry,
    risk_score,
    risk_level,
    risk_factors,
    recommended_action
FROM renewal_risk_analysis
WHERE risk_level IN ('CRITICAL', 'HIGH')
ORDER BY risk_score DESC, days_until_expiry ASC;

-- 4. Expired Policies Requiring Reinstatement or Lapsed Notification
SELECT
    p.policy_number,
    c.client_name,
    c.mobile_no,
    c.email,
    p.policy_type,
    p.expiry_date,
    p.premium_amount,
    p.days_to_expiry
FROM dim_policy p
JOIN dim_client c ON p.client_id = c.client_id
WHERE p.is_expired = TRUE
ORDER BY p.expiry_date DESC;

-- 5. Policies Expiring Within 30 Days (Upcoming Renewals)
SELECT
    p.policy_number,
    c.client_name,
    c.mobile_no,
    p.policy_type,
    p.expiry_date,
    p.days_to_expiry,
    p.premium_amount,
    p.premium_frequency
FROM dim_policy p
JOIN dim_client c ON p.client_id = c.client_id
WHERE p.is_expiring_30_days = TRUE AND p.is_expired = FALSE
ORDER BY p.days_to_expiry ASC;

-- 6. Missed Payments / Compliance Issues
SELECT
    r.policy_number,
    r.client_name,
    r.policy_type,
    r.missed_payments_count,
    r.payment_compliance_ratio,
    r.risk_level
FROM renewal_risk_analysis r
WHERE r.missed_payments_count > 0 OR r.payment_compliance_ratio < 100.00
ORDER BY r.missed_payments_count DESC;

-- 7. Data Quality Audit Summary by Category
SELECT
    check_category,
    status,
    COUNT(*) AS issue_count,
    GROUP_CONCAT(DISTINCT rejection_reason SEPARATOR ' | ') AS sample_reasons
FROM data_quality_audit
GROUP BY check_category, status
ORDER BY check_category;

-- 8. Pipeline Execution Health History
SELECT
    execution_id,
    start_time,
    end_time,
    duration_seconds,
    extracted_clients,
    extracted_policies,
    extracted_payments,
    accepted_records,
    rejected_records,
    loaded_records,
    status,
    error_message
FROM etl_pipeline_log
ORDER BY start_time DESC
LIMIT 10;
