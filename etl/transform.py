"""
Transformation & Analytical Modeling module for Insurance Renewal Data Pipeline.
Cleanses data, enforces validation rules, detects duplicates & invalid relationships,
computes renewal risk scores, monthly premium collections, and audits data quality.
"""

import logging
import re
from datetime import date, datetime
from typing import Dict, List, Tuple
import numpy as np
import pandas as pd

from etl.config import (
    VALID_POLICY_TYPES,
    VALID_FREQUENCIES,
    VALID_CLIENT_STATUSES,
    VALID_POLICY_STATUSES,
    VALID_PAYMENT_STATUSES,
    VALID_PAYMENT_MODES,
    RENEWAL_LOOKAHEAD_DAYS,
    CRITICAL_RENEWAL_DAYS,
)

logger = logging.getLogger(__name__)

PHONE_REGEX = re.compile(r"^\d{10}$")
EMAIL_REGEX = re.compile(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")


class TransformResult:
    """Holds transformed dimensional datasets, fact table, and analytical outputs."""
    def __init__(
        self,
        dim_clients: pd.DataFrame,
        dim_policies: pd.DataFrame,
        fact_payments: pd.DataFrame,
        renewal_risk: pd.DataFrame,
        monthly_summary: pd.DataFrame,
        data_quality_audit: pd.DataFrame,
        rejected_records: pd.DataFrame,
    ):
        self.dim_clients = dim_clients
        self.dim_policies = dim_policies
        self.fact_payments = fact_payments
        self.renewal_risk = renewal_risk
        self.monthly_summary = monthly_summary
        self.data_quality_audit = data_quality_audit
        self.rejected_records = rejected_records


def clean_string(val) -> str:
    """Trims whitespace and handles nulls gracefully."""
    if pd.isna(val) or val is None:
        return ""
    return str(val).strip()


def parse_date_safe(val):
    """Parses various date representations to a date object or None."""
    if pd.isna(val) or val is None or val == "":
        return None
    if isinstance(val, (date, datetime)):
        return val if isinstance(val, date) else val.date()
    try:
        return pd.to_datetime(val).date()
    except Exception:
        return None


def calculate_age(dob: date, ref_date: date) -> int:
    """Calculates age in years from date of birth."""
    if not dob:
        return None
    years = ref_date.year - dob.year
    if (ref_date.month, ref_date.day) < (dob.month, dob.day):
        years -= 1
    return max(0, years)


def calculate_tenure_months(join_date: date, ref_date: date) -> int:
    """Calculates tenure in months from join date."""
    if not join_date:
        return 0
    return max(0, (ref_date.year - join_date.year) * 12 + (ref_date.month - join_date.month))


def transform_data(
    df_clients_raw: pd.DataFrame,
    df_policies_raw: pd.DataFrame,
    df_payments_raw: pd.DataFrame,
    execution_id: str,
    as_of_date: date = None,
) -> TransformResult:
    """
    Main transformation pipeline executing data cleansing, quality checks,
    star schema enrichment, renewal risk modeling, and monthly financial summaries.
    """
    if as_of_date is None:
        as_of_date = date.today()

    logger.info(f"Initiating ETL transformation (Execution ID: {execution_id}, As-Of Date: {as_of_date})...")

    audit_records: List[Dict] = []
    rejected_rows: List[Dict] = []

    # =========================================================================
    # 1. CLIENT CLEANSING & VALIDATION
    # =========================================================================
    logger.info("Transforming & Auditing Client records...")
    df_clients = df_clients_raw.copy()

    valid_client_indices = []
    seen_mobile_numbers = set()

    for idx, row in df_clients.iterrows():
        cid = row.get("client_id")
        cname = clean_string(row.get("client_name"))
        mobile = clean_string(row.get("mobile_no"))
        email = clean_string(row.get("email"))
        status = clean_string(row.get("status")).upper() or "ACTIVE"
        dob = parse_date_safe(row.get("dob"))
        join_date = parse_date_safe(row.get("join_date"))

        is_rejected = False
        reasons = []

        # Name check
        if not cname:
            is_rejected = True
            reasons.append("Missing client name")

        # Mobile validation (10 digits)
        digits_only = re.sub(r"\D", "", mobile)
        if len(digits_only) == 10:
            mobile = digits_only
            df_clients.at[idx, "mobile_no"] = mobile
        else:
            is_rejected = True
            reasons.append(f"Invalid mobile number format ({mobile}), expected 10 digits")

        # Duplicate mobile check
        if mobile in seen_mobile_numbers:
            is_rejected = True
            reasons.append(f"Duplicate mobile number ({mobile}) detected")
        else:
            seen_mobile_numbers.add(mobile)

        # Email validation
        if email and not EMAIL_REGEX.match(email):
            audit_records.append({
                "execution_id": execution_id,
                "check_category": "FORMAT_WARNING",
                "table_name": "Client",
                "record_id": str(cid),
                "field_name": "email",
                "status": "WARNING",
                "rejection_reason": f"Email format ({email}) is non-standard but accepted",
            })

        # DOB check
        if not dob:
            is_rejected = True
            reasons.append("Missing or unparseable Date of Birth")
        elif dob >= as_of_date:
            is_rejected = True
            reasons.append("Date of Birth cannot be in the future")

        if is_rejected:
            reason_str = "; ".join(reasons)
            audit_records.append({
                "execution_id": execution_id,
                "check_category": "DATA_INTEGRITY",
                "table_name": "Client",
                "record_id": str(cid),
                "field_name": "client_record",
                "status": "REJECTED",
                "rejection_reason": reason_str,
            })
            rejected_rows.append({
                "entity": "Client",
                "record_id": str(cid),
                "reason": reason_str,
                "raw_data": str(row.to_dict()),
            })
        else:
            valid_client_indices.append(idx)
            audit_records.append({
                "execution_id": execution_id,
                "check_category": "CLIENT_VALIDATION",
                "table_name": "Client",
                "record_id": str(cid),
                "field_name": "all",
                "status": "ACCEPTED",
                "rejection_reason": "Passed all client demographic and uniqueness constraints",
            })

    df_clients_clean = df_clients.loc[valid_client_indices].copy()
    valid_client_ids = set(df_clients_clean["client_id"])

    # Enrich dim_client fields
    if not df_clients_clean.empty:
        df_clients_clean["client_name"] = df_clients_clean["client_name"].apply(clean_string)
        df_clients_clean["email"] = df_clients_clean["email"].apply(clean_string)
        df_clients_clean["address"] = df_clients_clean["address"].apply(clean_string)
        df_clients_clean["city"] = df_clients_clean["city"].apply(clean_string)
        df_clients_clean["status"] = df_clients_clean["status"].apply(lambda s: clean_string(s).upper() or "ACTIVE")
        df_clients_clean["dob"] = df_clients_clean["dob"].apply(parse_date_safe)
        df_clients_clean["join_date"] = df_clients_clean["join_date"].apply(parse_date_safe)
        df_clients_clean["age"] = df_clients_clean["dob"].apply(lambda d: calculate_age(d, as_of_date))
        df_clients_clean["tenure_months"] = df_clients_clean["join_date"].apply(lambda d: calculate_tenure_months(d, as_of_date))
    else:
        df_clients_clean = pd.DataFrame(columns=[
            "client_id", "client_name", "dob", "mobile_no", "email", "address",
            "city", "join_date", "nominee", "nominee_relation", "status", "age", "tenure_months"
        ])

    # =========================================================================
    # 2. POLICY CLEANSING & VALIDATION
    # =========================================================================
    logger.info("Transforming & Auditing Policy records...")
    df_policies = df_policies_raw.copy()

    valid_policy_indices = []
    seen_policy_numbers = set()

    # Pre-map parent cycle lineage
    parent_map: Dict[int, int] = {}
    for _, r in df_policies.iterrows():
        pid = r.get("policy_id")
        parent_id = r.get("parent_policy_id")
        if pd.notna(parent_id) and parent_id:
            parent_map[int(pid)] = int(parent_id)

    for idx, row in df_policies.iterrows():
        pid = row.get("policy_id")
        pnum = clean_string(row.get("policy_number"))
        cid = row.get("client_id")
        ptype = clean_string(row.get("policy_type"))
        pstatus = clean_string(row.get("policy_status")).upper() or "ACTIVE"
        pfreq = clean_string(row.get("premium_frequency"))
        prem = row.get("premium_amount")
        sdate = parse_date_safe(row.get("start_date"))
        edate = parse_date_safe(row.get("expiry_date"))

        is_rejected = False
        reasons = []

        if not pnum:
            is_rejected = True
            reasons.append("Missing policy number")

        if pnum in seen_policy_numbers:
            is_rejected = True
            reasons.append(f"Duplicate policy number ({pnum})")
        else:
            seen_policy_numbers.add(pnum)

        # Referential integrity check
        if cid not in valid_client_ids:
            is_rejected = True
            reasons.append(f"Orphan policy: client_id {cid} does not exist in accepted clients")

        # Premium amount validation
        try:
            prem_float = float(prem)
            if prem_float <= 0:
                is_rejected = True
                reasons.append(f"Non-positive premium amount ({prem})")
        except (ValueError, TypeError):
            is_rejected = True
            reasons.append(f"Invalid premium amount value ({prem})")

        # Date ordering logic
        if not sdate or not edate:
            is_rejected = True
            reasons.append("Missing start or expiry date")
        elif edate < sdate:
            is_rejected = True
            reasons.append(f"Invalid date logic: expiry ({edate}) is earlier than start ({sdate})")

        if is_rejected:
            reason_str = "; ".join(reasons)
            audit_records.append({
                "execution_id": execution_id,
                "check_category": "POLICY_VALIDATION",
                "table_name": "Policy",
                "record_id": str(pid),
                "field_name": "policy_record",
                "status": "REJECTED",
                "rejection_reason": reason_str,
            })
            rejected_rows.append({
                "entity": "Policy",
                "record_id": str(pid),
                "reason": reason_str,
                "raw_data": str(row.to_dict()),
            })
        else:
            valid_policy_indices.append(idx)
            audit_records.append({
                "execution_id": execution_id,
                "check_category": "POLICY_VALIDATION",
                "table_name": "Policy",
                "record_id": str(pid),
                "field_name": "all",
                "status": "ACCEPTED",
                "rejection_reason": "Passed policy constraints, referential integrity, and date logic",
            })

    df_policies_clean = df_policies.loc[valid_policy_indices].copy()
    valid_policy_ids = set(df_policies_clean["policy_id"]) if ("policy_id" in df_policies_clean.columns and not df_policies_clean.empty) else set()

    # Compute renewal lineage cycles
    def compute_cycle(pid: int) -> int:
        cycle = 0
        curr = pid
        visited = set()
        while curr in parent_map and curr not in visited:
            visited.add(curr)
            curr = parent_map[curr]
            cycle += 1
        return cycle

    if not df_policies_clean.empty:
        df_policies_clean["policy_number"] = df_policies_clean["policy_number"].apply(clean_string)
        df_policies_clean["policy_type"] = df_policies_clean["policy_type"].apply(clean_string)
        df_policies_clean["premium_frequency"] = df_policies_clean["premium_frequency"].apply(clean_string)
        df_policies_clean["policy_status"] = df_policies_clean["policy_status"].apply(lambda s: clean_string(s).upper() or "ACTIVE")
        df_policies_clean["start_date"] = df_policies_clean["start_date"].apply(parse_date_safe)
        df_policies_clean["expiry_date"] = df_policies_clean["expiry_date"].apply(parse_date_safe)
        df_policies_clean["premium_amount"] = df_policies_clean["premium_amount"].astype(float)
        df_policies_clean["renewal_cycle"] = df_policies_clean["policy_id"].apply(compute_cycle)

        # Days to expiry & status flags
        def calc_days_to_expiry(ed: date) -> int:
            return (ed - as_of_date).days if ed else 0

        df_policies_clean["days_to_expiry"] = df_policies_clean["expiry_date"].apply(calc_days_to_expiry)
        df_policies_clean["is_expired"] = (df_policies_clean["days_to_expiry"] < 0) & (df_policies_clean["policy_status"] != "RENEWED")
        df_policies_clean["is_expiring_30_days"] = (
            (df_policies_clean["days_to_expiry"] >= 0)
            & (df_policies_clean["days_to_expiry"] <= RENEWAL_LOOKAHEAD_DAYS)
            & (df_policies_clean["policy_status"] == "ACTIVE")
        )
    else:
        df_policies_clean = pd.DataFrame(columns=[
            "policy_id", "policy_number", "client_id", "policy_type", "start_date",
            "expiry_date", "premium_amount", "premium_frequency", "policy_status",
            "parent_policy_id", "renewal_cycle", "days_to_expiry", "is_expiring_30_days", "is_expired"
        ])

    # =========================================================================
    # 3. PAYMENT CLEANSING & VALIDATION
    # =========================================================================
    logger.info("Transforming & Auditing Payment records...")
    df_payments = df_payments_raw.copy()

    valid_payment_indices = []

    for idx, row in df_payments.iterrows():
        pay_id = row.get("payment_id")
        pid = row.get("policy_id")
        cid = row.get("client_id")
        pdate = parse_date_safe(row.get("payment_date"))
        amount = row.get("payment_amount")
        status = clean_string(row.get("payment_status")).upper() or "COMPLETED"

        is_rejected = False
        reasons = []

        # Referential checks
        if pid not in valid_policy_ids:
            is_rejected = True
            reasons.append(f"Orphan payment: policy_id {pid} does not exist in accepted policies")

        if cid not in valid_client_ids:
            is_rejected = True
            reasons.append(f"Orphan payment: client_id {cid} does not exist in accepted clients")

        # Amount check
        try:
            amt_float = float(amount)
            if amt_float <= 0:
                is_rejected = True
                reasons.append(f"Non-positive payment amount ({amount})")
        except (ValueError, TypeError):
            is_rejected = True
            reasons.append(f"Invalid payment amount ({amount})")

        if not pdate:
            is_rejected = True
            reasons.append("Missing payment date")

        if is_rejected:
            reason_str = "; ".join(reasons)
            audit_records.append({
                "execution_id": execution_id,
                "check_category": "PAYMENT_INTEGRITY",
                "table_name": "Payment",
                "record_id": str(pay_id),
                "field_name": "payment_record",
                "status": "REJECTED",
                "rejection_reason": reason_str,
            })
            rejected_rows.append({
                "entity": "Payment",
                "record_id": str(pay_id),
                "reason": reason_str,
                "raw_data": str(row.to_dict()),
            })
        else:
            valid_payment_indices.append(idx)
            audit_records.append({
                "execution_id": execution_id,
                "check_category": "PAYMENT_VALIDATION",
                "table_name": "Payment",
                "record_id": str(pay_id),
                "field_name": "all",
                "status": "ACCEPTED",
                "rejection_reason": f"Payment accepted ({status})",
            })

    df_payments_clean = df_payments.loc[valid_payment_indices].copy()
    if not df_payments_clean.empty:
        df_payments_clean["payment_date"] = df_payments_clean["payment_date"].apply(parse_date_safe)
        df_payments_clean["payment_year"] = df_payments_clean["payment_date"].apply(lambda d: d.year if d else 0)
        df_payments_clean["payment_month"] = df_payments_clean["payment_date"].apply(lambda d: d.month if d else 0)
        df_payments_clean["payment_amount"] = df_payments_clean["payment_amount"].astype(float)
        df_payments_clean["payment_mode"] = df_payments_clean["payment_mode"].apply(clean_string)
        df_payments_clean["payment_status"] = df_payments_clean["payment_status"].apply(lambda s: clean_string(s).upper() or "COMPLETED")
        df_payments_clean["remark"] = df_payments_clean["remark"].apply(clean_string)
        df_payments_clean["transaction_ref"] = df_payments_clean["transaction_ref"].apply(clean_string)
        df_payments_clean["is_valid_collection"] = df_payments_clean["payment_status"] == "COMPLETED"
    else:
        df_payments_clean = pd.DataFrame(columns=[
            "payment_id", "policy_id", "client_id", "payment_date", "payment_year",
            "payment_month", "payment_amount", "payment_mode", "payment_status",
            "remark", "transaction_ref", "is_valid_collection"
        ])

    # =========================================================================
    # 4. RENEWAL RISK MODELING & CHURN PREDICTION
    # =========================================================================
    logger.info("Computing Renewal Risk Scores and Churn Indicators...")
    renewal_risk_records = []

    # Map payments per policy
    completed_payments_by_policy: Dict[int, float] = {}
    total_completed_count: Dict[int, int] = {}
    void_reversed_by_policy: Dict[int, int] = {}

    for _, pay in df_payments_clean.iterrows():
        pid = pay["policy_id"]
        amt = pay["payment_amount"]
        stat = pay["payment_status"]

        if stat == "COMPLETED":
            completed_payments_by_policy[pid] = completed_payments_by_policy.get(pid, 0.0) + amt
            total_completed_count[pid] = total_completed_count.get(pid, 0) + 1
        elif stat in ("VOID", "REVERSED", "FAILED"):
            void_reversed_by_policy[pid] = void_reversed_by_policy.get(pid, 0) + 1

    # Client dictionary lookup
    client_lookup = {r["client_id"]: r["client_name"] for _, r in df_clients_clean.iterrows()}

    for _, p in df_policies_clean.iterrows():
        pid = p["policy_id"]
        cid = p["client_id"]
        pnum = p["policy_number"]
        ptype = p["policy_type"]
        pstatus = p["policy_status"]
        edate = p["expiry_date"]
        days_left = p["days_to_expiry"]
        premium = p["premium_amount"]
        freq = p["premium_frequency"]
        cname = client_lookup.get(cid, "Unknown Client")

        # Skip already renewed or cancelled policies from active renewal risk tracking
        if pstatus in ("RENEWED", "CANCELLED"):
            continue

        paid_amount = completed_payments_by_policy.get(pid, 0.0)
        paid_count = total_completed_count.get(pid, 0)
        void_count = void_reversed_by_policy.get(pid, 0)

        # Expected payments calculation
        expected_payments = 1
        if freq == "Monthly":
            expected_payments = 12
        elif freq == "Quarterly":
            expected_payments = 4
        elif freq == "Semi-Annual":
            expected_payments = 2

        # Payment compliance ratio
        compliance_ratio = 100.0
        if paid_count < expected_payments:
            compliance_ratio = round((paid_count / expected_payments) * 100.0, 2)
        if paid_count == 0:
            compliance_ratio = 0.0

        missed_count = max(0, expected_payments - paid_count)

        # ---------------------------------------------------------------------
        # Multi-factor Risk Scoring Formula (0 to 100 scale):
        # - Expiry Proximity (0 to 45 pts)
        # - Payment Compliance Deficit (0 to 35 pts)
        # - Bounced/Reversed History (0 to 15 pts)
        # - Expired Penalty (+25 pts)
        # ---------------------------------------------------------------------
        score = 0.0
        risk_factors = []

        # Expiry Proximity factor
        if days_left < 0:
            score += 50.0
            risk_factors.append(f"Policy already expired {abs(days_left)} days ago")
        elif days_left <= CRITICAL_RENEWAL_DAYS:
            score += 40.0
            risk_factors.append(f"Critical urgency: expires in {days_left} days")
        elif days_left <= RENEWAL_LOOKAHEAD_DAYS:
            score += 25.0
            risk_factors.append(f"Expiring soon: {days_left} days remaining")
        elif days_left <= 60:
            score += 10.0
            risk_factors.append(f"Moderate horizon: {days_left} days remaining")

        # Compliance Deficit factor
        compliance_deficit = max(0.0, 100.0 - compliance_ratio)
        score += compliance_deficit * 0.35
        if compliance_ratio < 100.0:
            risk_factors.append(f"Payment compliance at {compliance_ratio}% ({missed_count} missed payments)")

        # Void / Reversed Penalty
        if void_count > 0:
            score += min(15.0, void_count * 7.5)
            risk_factors.append(f"{void_count} failed/reversed transaction(s) detected")

        # Cap score at 100
        score = min(100.0, round(score, 1))

        # Assign Risk Tier and Prescriptive Action
        if score >= 75.0 or days_left < 0:
            level = "CRITICAL"
            action = "Dispatch urgent outreach via phone & WhatsApp; offer 5% renewal retention waiver or customized payment plan."
        elif score >= 50.0 or days_left <= CRITICAL_RENEWAL_DAYS:
            level = "HIGH"
            action = "Initiate agent priority calling; trigger automated multi-channel renewal reminder."
        elif score >= 25.0 or days_left <= RENEWAL_LOOKAHEAD_DAYS:
            level = "MEDIUM"
            action = "Send email reminder with one-click digital renewal link."
        else:
            level = "LOW"
            action = "Automated standard statement & schedule renewal prompt 30 days prior."

        renewal_risk_records.append({
            "policy_id": pid,
            "policy_number": pnum,
            "client_id": cid,
            "client_name": cname,
            "policy_type": ptype,
            "expiry_date": edate,
            "days_until_expiry": days_left,
            "payment_compliance_ratio": compliance_ratio,
            "missed_payments_count": missed_count,
            "risk_score": score,
            "risk_level": level,
            "risk_factors": " | ".join(risk_factors) if risk_factors else "Standard policy lifecycle",
            "recommended_action": action,
            "assessed_at": datetime.now(),
        })

    df_renewal_risk = pd.DataFrame(renewal_risk_records)

    # =========================================================================
    # 5. MONTHLY PREMIUM SUMMARY AGGREGATION
    # =========================================================================
    logger.info("Aggregating Monthly Premium Summary Collections...")
    monthly_summary_records = []

    # Map month numbers to names
    month_names = {
        1: "January", 2: "February", 3: "March", 4: "April", 5: "May", 6: "June",
        7: "July", 8: "August", 9: "September", 10: "October", 11: "November", 12: "December"
    }

    if not df_payments_clean.empty:
        grouped = df_payments_clean.groupby(["payment_year", "payment_month"])
        for (yr, mo), group in grouped:
            if yr == 0 or mo == 0:
                continue
            completed_slice = group[group["payment_status"] == "COMPLETED"]
            void_slice = group[group["payment_status"].isin(["VOID", "REVERSED"])]

            total_collected = float(completed_slice["payment_amount"].sum())
            total_count = int(len(completed_slice))
            void_count = int(len(void_slice))
            void_amount = float(void_slice["payment_amount"].sum())

            # Estimate active policies during that period
            active_count = len(df_policies_clean[df_policies_clean["policy_status"] == "ACTIVE"])

            monthly_summary_records.append({
                "year_num": int(yr),
                "month_num": int(mo),
                "month_name": month_names.get(mo, str(mo)),
                "total_collected": total_collected,
                "total_payments_count": total_count,
                "void_reversed_count": void_count,
                "void_reversed_amount": void_amount,
                "active_policies_count": active_count,
                "updated_at": datetime.now(),
            })

    df_monthly_summary = pd.DataFrame(monthly_summary_records)
    if not df_monthly_summary.empty:
        df_monthly_summary = df_monthly_summary.sort_values(by=["year_num", "month_num"], ascending=[False, False])

    df_audit = pd.DataFrame(audit_records)
    df_rejected = pd.DataFrame(rejected_rows)

    logger.info(
        f"Transformation Complete: "
        f"{len(df_clients_clean)} clean clients, {len(df_policies_clean)} clean policies, "
        f"{len(df_payments_clean)} clean payments, {len(df_renewal_risk)} risk profiles, "
        f"{len(df_monthly_summary)} monthly aggregations, {len(df_rejected)} rejected records."
    )

    return TransformResult(
        dim_clients=df_clients_clean,
        dim_policies=df_policies_clean,
        fact_payments=df_payments_clean,
        renewal_risk=df_renewal_risk,
        monthly_summary=df_monthly_summary,
        data_quality_audit=df_audit,
        rejected_records=df_rejected,
    )
