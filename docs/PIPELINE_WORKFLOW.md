# ETL Pipeline Workflow & Transformation Specification

## 1. End-to-End Data Pipeline Execution Sequence

```
1. TRIGGER:
   - CLI execution (`python run_pipeline.py`)
   - Windows batch job (`run_pipeline.bat`)
   - Automated Daily Schedule (Task Scheduler / Cron)

2. EXTRACT:
   - Open operational database connection (`insurance_db`).
   - Execute bulk query:
       * Client records
       * Policy records
       * Payment transaction records
   - Close operational connection immediately.

3. TRANSFORM:
   - Client Cleansing:
       * Strip whitespace from text fields
       * Standardize mobile numbers to 10 digits
       * Validate email addresses using regex
       * Calculate customer age and tenure in months
   - Referential Integrity:
       * Verify policy.client_id exists in accepted clients
       * Verify payment.policy_id exists in accepted policies
       * Verify payment.client_id exists in accepted clients
   - Date Logic:
       * Verify expiry_date >= start_date
   - Financial Logic:
       * Verify premium_amount > 0 and payment_amount > 0
   - Segregation:
       * Passed rows -> Accepted staging
       * Failed rows -> Rejected quarantine & logged to data_quality_audit
   - Analytical Calculations:
       * Compute renewal_cycle from parent_policy_id hierarchy
       * Compute days_to_expiry & expiry window flags
       * Execute Multi-factor Renewal Risk Scoring Model
       * Aggregate monthly premium summary excluding VOID/REVERSED txns

4. LOAD:
   - Open reporting database connection (`insurance_reporting_db`).
   - Begin database transaction.
   - Upsert `dim_client` using ON DUPLICATE KEY UPDATE.
   - Fetch generated surrogate keys (`client_key`).
   - Upsert `dim_policy` using ON DUPLICATE KEY UPDATE.
   - Fetch generated surrogate keys (`policy_key`).
   - Upsert `fact_payment` with mapped surrogate keys.
   - Upsert `renewal_risk_analysis`.
   - Upsert `monthly_premium_summary`.
   - Insert `data_quality_audit` records for current run.
   - Commit database transaction.

5. MONITORING & TELEMETRY:
   - Compute duration in seconds.
   - Record run status (`SUCCESS` / `COMPLETED_WITH_ISSUES` / `FAILED`) in `etl_pipeline_log`.
   - Emit structured execution JSON summary to console.
```

## 2. Data Cleansing & Validation Rules Dictionary

| Field | Rule / Constraint | Action on Failure |
|---|---|---|
| `client_name` | Must be non-empty after trim | **REJECT**: Log "Missing client name" |
| `mobile_no` | Must contain exactly 10 numeric digits | **REJECT**: Log "Invalid mobile number format" |
| `mobile_no` (uniqueness) | Must not duplicate previously seen numbers | **REJECT**: Log "Duplicate mobile number detected" |
| `email` | Standard RFC email format | **WARNING**: If format irregular, accept with audit warning |
| `dob` | Must be a valid date $\le \text{current\_date}$ | **REJECT**: Log "DOB cannot be in future" |
| `policy_number` | Must be non-empty and unique | **REJECT**: Log "Missing or duplicate policy number" |
| `client_id` (in Policy) | Must refer to valid accepted Client | **REJECT**: Log "Orphan policy: client_id does not exist" |
| `expiry_date` | Must be $\ge \text{start\_date}$ | **REJECT**: Log "Expiry earlier than start date" |
| `premium_amount` | Must be numeric and $> 0$ | **REJECT**: Log "Non-positive premium amount" |
| `payment_amount` | Must be numeric and $> 0$ | **REJECT**: Log "Non-positive payment amount" |
| `payment_status` | Must be one of `COMPLETED`, `PENDING`, `FAILED`, `VOID`, `REVERSED` | Default to `COMPLETED` |
