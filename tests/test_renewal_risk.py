"""
Unit tests for Renewal Risk Assessment, Scoring Algorithm & Prescriptive Actions.
"""

from datetime import date
import pandas as pd
import pytest

from etl.transform import transform_data

def test_renewal_risk_expired_policy():
    as_of = date(2026, 11, 4)

    df_clients = pd.DataFrame([{
        "client_id": 1,
        "client_name": "Test Client",
        "dob": "1980-01-01",
        "mobile_no": "9812345678",
        "email": "test@example.com",
        "address": "Street 1",
        "city": "Delhi",
        "join_date": "2020-01-01",
        "nominee": "Nominee",
        "nominee_relation": "Spouse",
        "status": "ACTIVE"
    }])

    # Expired 15 days ago
    df_policies = pd.DataFrame([{
        "policy_id": 10,
        "policy_number": "POL-EXPIRED-01",
        "client_id": 1,
        "policy_type": "Health",
        "start_date": "2025-10-20",
        "expiry_date": "2026-10-20", # Expired
        "premium_amount": 10000.0,
        "premium_frequency": "Annual",
        "policy_status": "EXPIRED",
        "parent_policy_id": None
    }])

    df_payments = pd.DataFrame([{
        "payment_id": 100,
        "policy_id": 10,
        "client_id": 1,
        "payment_date": "2025-10-20",
        "payment_amount": 10000.0,
        "payment_mode": "UPI",
        "payment_status": "COMPLETED",
        "remark": "Cleared",
        "transaction_ref": "TXN-01"
    }])

    res = transform_data(df_clients, df_policies, df_payments, "TEST-RISK-01", as_of_date=as_of)

    assert len(res.renewal_risk) == 1
    risk_row = res.renewal_risk.iloc[0]
    assert risk_row["risk_level"] == "CRITICAL", "Expired policy must be marked CRITICAL"
    assert risk_row["days_until_expiry"] < 0
    assert "expired" in risk_row["risk_factors"].lower()

def test_renewal_risk_critical_upcoming_expiry():
    as_of = date(2026, 11, 4)

    df_clients = pd.DataFrame([{
        "client_id": 2,
        "client_name": "Urgent Client",
        "dob": "1990-01-01",
        "mobile_no": "9876543210",
        "email": "urgent@example.com",
        "address": "Street 2",
        "city": "Mumbai",
        "join_date": "2021-01-01",
        "nominee": "Nominee",
        "nominee_relation": "Spouse",
        "status": "ACTIVE"
    }])

    # Expiring in 4 days
    df_policies = pd.DataFrame([{
        "policy_id": 20,
        "policy_number": "POL-CRIT-02",
        "client_id": 2,
        "policy_type": "Life",
        "start_date": "2025-11-08",
        "expiry_date": "2026-11-08", # 4 days left
        "premium_amount": 15000.0,
        "premium_frequency": "Annual",
        "policy_status": "ACTIVE",
        "parent_policy_id": None
    }])

    df_payments = pd.DataFrame([{
        "payment_id": 200,
        "policy_id": 20,
        "client_id": 2,
        "payment_date": "2025-11-08",
        "payment_amount": 15000.0,
        "payment_mode": "Net Banking",
        "payment_status": "COMPLETED",
        "remark": "Paid",
        "transaction_ref": "TXN-02"
    }])

    res = transform_data(df_clients, df_policies, df_payments, "TEST-RISK-02", as_of_date=as_of)
    risk_row = res.renewal_risk.iloc[0]

    assert risk_row["days_until_expiry"] == 4
    assert risk_row["risk_level"] in ("HIGH", "CRITICAL")
    assert "critical urgency" in risk_row["risk_factors"].lower()

def test_renewal_risk_low_risk_healthy_policy():
    as_of = date(2026, 11, 4)

    df_clients = pd.DataFrame([{
        "client_id": 3,
        "client_name": "Safe Client",
        "dob": "1985-01-01",
        "mobile_no": "9811122233",
        "email": "safe@example.com",
        "address": "Street 3",
        "city": "Pune",
        "join_date": "2022-01-01",
        "nominee": "Nominee",
        "nominee_relation": "Spouse",
        "status": "ACTIVE"
    }])

    # Expiring next year (300 days)
    df_policies = pd.DataFrame([{
        "policy_id": 30,
        "policy_number": "POL-SAFE-03",
        "client_id": 3,
        "policy_type": "Home",
        "start_date": "2026-08-01",
        "expiry_date": "2027-08-01",
        "premium_amount": 8000.0,
        "premium_frequency": "Annual",
        "policy_status": "ACTIVE",
        "parent_policy_id": None
    }])

    df_payments = pd.DataFrame([{
        "payment_id": 300,
        "policy_id": 30,
        "client_id": 3,
        "payment_date": "2026-08-01",
        "payment_amount": 8000.0,
        "payment_mode": "Credit Card",
        "payment_status": "COMPLETED",
        "remark": "Full payment",
        "transaction_ref": "TXN-03"
    }])

    res = transform_data(df_clients, df_policies, df_payments, "TEST-RISK-03", as_of_date=as_of)
    risk_row = res.renewal_risk.iloc[0]

    assert risk_row["risk_level"] == "LOW"
    assert risk_row["risk_score"] < 25.0
    assert risk_row["payment_compliance_ratio"] == 100.0
