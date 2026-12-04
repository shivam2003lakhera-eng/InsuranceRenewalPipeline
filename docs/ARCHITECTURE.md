# Architecture & Design Specification

## 1. Architectural Principles

The **Insurance Renewal & Analytics Data Pipeline** is engineered around four core tenets:

1. **Separation of Concerns (OLTP vs OLAP)**:
   - High-throughput operational tasks (client onboarding, policy changes, payment receipts) operate strictly on `insurance_db`.
   - Complex analytical aggregation (monthly financial summaries, lapse risk forecasting, audit telemetry) is offloaded to `insurance_reporting_db` via the Python ETL engine.
   - Prevents table locking, transaction degradation, and CPU contention on the operational database.

2. **Immutable Audit Preservation (Zero Hard Deletes)**:
   - In accordance with insurance regulatory compliance (IRDAI, GDPR), customer demographics and financial histories must never be deleted.
   - Client records are toggled between `ACTIVE` and `INACTIVE`.
   - Policy records transition through explicit states (`ACTIVE` -> `PENDING_RENEWAL` -> `RENEWED`, or `CANCELLED`).
   - Disputed or failed payments transition to `VOID` or `REVERSED`.

3. **Deterministic Renewal Lineage**:
   - Instead of overwriting expiration dates on old policy records, every renewal produces an independent child policy linked via `parent_policy_id`.
   - The predecessor policy is atomically transitioned to `RENEWED`.
   - Full historical terms, premium increments, and coverage changes remain audit-traversable.

4. **Fault-Tolerant ETL Quarantine**:
   - Invalid records (bad phone numbers, inverted dates, negative premiums, orphan keys) do not crash the pipeline.
   - Contaminated records are quarantined into `data_quality_audit` with diagnostic reasons.
   - The run completes under `COMPLETED_WITH_ISSUES` status, enabling data stewards to investigate without halting business intelligence.

---

## 2. Dimensional Model (Star Schema)

### Dimension: `dim_client`
- **Surrogate Key**: `client_key` (Auto Increment Integer)
- **Natural Key**: `client_id` (Unique from operational DB)
- **Attributes**: `client_name`, `dob`, `age`, `mobile_no`, `email`, `address`, `city`, `join_date`, `tenure_months`, `status`
- **Enrichments**: `age` computed at runtime, `tenure_months` elapsed.

### Dimension: `dim_policy`
- **Surrogate Key**: `policy_key` (Auto Increment Integer)
- **Natural Key**: `policy_id` (Unique from operational DB)
- **Attributes**: `policy_number`, `client_id`, `policy_type`, `start_date`, `expiry_date`, `premium_amount`, `premium_frequency`, `policy_status`, `parent_policy_id`
- **Enrichments**:
  - `renewal_cycle`: Depth of renewal chain (0 for original, 1 for 1st renewal, 2 for 2nd renewal).
  - `days_to_expiry`: Days until expiration as of pipeline run.
  - `is_expiring_30_days`: Boolean flag for 30-day lookahead window.
  - `is_expired`: Boolean flag for active lapsed policies.

### Fact Table: `fact_payment`
- **Surrogate Key**: `payment_key` (Auto Increment Integer)
- **Natural Key**: `payment_id` (Unique from operational DB)
- **Foreign Keys**: `client_key` (references `dim_client`), `policy_key` (references `dim_policy`)
- **Degenerate Dimensions / Measures**: `payment_date`, `payment_year`, `payment_month`, `payment_amount`, `payment_mode`, `payment_status`, `is_valid_collection`, `transaction_ref`, `remark`
- **Grain**: Exactly one row per financial transaction receipt.

---

## 3. Automated Renewal Risk Scoring Model

The risk calculation engine evaluates policies on a normalized **0 to 100 Risk Score**:

$$ \text{Risk Score} = \text{Expiry Proximity} + \text{Compliance Deficit} + \text{Failed Payment Penalty} + \text{Lapse Penalty} $$

### Factor Weights:
1. **Expiry Proximity (0 to 45 pts)**:
   - Already expired: $+50$ pts (Forces Critical)
   - $\le 7$ days to expiry: $+40$ pts
   - $\le 30$ days to expiry: $+25$ pts
   - $\le 60$ days to expiry: $+10$ pts
2. **Payment Compliance Deficit (0 to 35 pts)**:
   - Evaluates ratio of completed payments vs. expected frequency payments.
   - Deficit weight: $(100 - \text{compliance\_ratio}) \times 0.35$.
3. **Transaction Bounces / Reversals (0 to 15 pts)**:
   - $+7.5$ pts per `VOID` or `REVERSED` transaction record.

### Risk Tiers & Prescriptive Action Matrix:
| Score / Condition | Risk Level | Prescriptive Action |
|---|---|---|
| Score $\ge 75$ or Expired | **CRITICAL** | Urgent outreach via phone & WhatsApp; offer 5% renewal retention waiver or customized payment installment plan. |
| Score $\ge 50$ or $\le 7$ days | **HIGH** | Initiate agent priority calling; trigger automated multi-channel renewal reminder. |
| Score $\ge 25$ or $\le 30$ days | **MEDIUM** | Send email reminder with one-click digital renewal payment link. |
| Score $< 25$ | **LOW** | Automated standard statement & schedule renewal prompt 30 days prior. |
