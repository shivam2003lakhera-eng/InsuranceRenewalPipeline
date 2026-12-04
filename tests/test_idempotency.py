"""
Unit tests for Pipeline Idempotency & Repeatability.
Verifies that processing the same operational data multiple times produces deterministic,
duplicate-free datasets suitable for ON DUPLICATE KEY UPDATE loading.
"""

from datetime import date
import pandas as pd
import pytest

from etl.transform import transform_data

def test_transformation_idempotency():
    as_of = date(2026, 11, 4)

    df_clients = pd.DataFrame([{
        "client_id": 1,
        "client_name": "Idempotent User",
        "dob": "1990-01-01",
        "mobile_no": "9998887776",
        "email": "idem@example.com",
        "address": "404 Route",
        "city": "Bengaluru",
        "join_date": "2021-05-10",
        "nominee": "Nominee",
        "nominee_relation": "Spouse",
        "status": "ACTIVE"
    }])

    df_policies = pd.DataFrame([{
        "policy_id": 50,
        "policy_number": "POL-IDEM-01",
        "client_id": 1,
        "policy_type": "Life",
        "start_date": "2025-05-10",
        "expiry_date": "2026-05-10",
        "premium_amount": 12000.0,
        "premium_frequency": "Annual",
        "policy_status": "ACTIVE",
        "parent_policy_id": None
    }])

    df_payments = pd.DataFrame([{
        "payment_id": 500,
        "policy_id": 50,
        "client_id": 1,
        "payment_date": "2025-05-10",
        "payment_amount": 12000.0,
        "payment_mode": "UPI",
        "payment_status": "COMPLETED",
        "remark": "Annual fee",
        "transaction_ref": "TXN-IDEM-500"
    }])

    # Run 1
    res1 = transform_data(df_clients, df_policies, df_payments, "EXEC-01", as_of_date=as_of)

    # Run 2 with different execution ID
    res2 = transform_data(df_clients, df_policies, df_payments, "EXEC-02", as_of_date=as_of)

    # Output dimensions and business values must be identical
    assert len(res1.dim_clients) == len(res2.dim_clients) == 1
    assert len(res1.dim_policies) == len(res2.dim_policies) == 1
    assert len(res1.fact_payments) == len(res2.fact_payments) == 1
    assert len(res1.renewal_risk) == len(res2.renewal_risk) == 1
    assert len(res1.monthly_summary) == len(res2.monthly_summary) == 1

    # Verify key consistency for upsert
    assert res1.dim_clients.iloc[0]["client_id"] == res2.dim_clients.iloc[0]["client_id"]
    assert res1.dim_policies.iloc[0]["policy_id"] == res2.dim_policies.iloc[0]["policy_id"]
    assert res1.fact_payments.iloc[0]["payment_id"] == res2.fact_payments.iloc[0]["payment_id"]
    assert res1.renewal_risk.iloc[0]["risk_score"] == res2.renewal_risk.iloc[0]["risk_score"]
