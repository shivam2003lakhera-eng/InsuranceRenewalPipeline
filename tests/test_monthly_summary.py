"""
Unit tests for Monthly Premium Collections Aggregation & VOID/REVERSED Exclusion.
"""

from datetime import date
import pandas as pd
import pytest

from etl.transform import transform_data

def test_monthly_premium_aggregation_excludes_void():
    df_clients = pd.DataFrame([{
        "client_id": 1,
        "client_name": "Finance Client",
        "dob": "1980-01-01",
        "mobile_no": "9812345678",
        "email": "fin@example.com",
        "address": "Street 1",
        "city": "Mumbai",
        "join_date": "2020-01-01",
        "nominee": "Nominee",
        "nominee_relation": "Spouse",
        "status": "ACTIVE"
    }])

    df_policies = pd.DataFrame([{
        "policy_id": 10,
        "policy_number": "POL-FIN-01",
        "client_id": 1,
        "policy_type": "Term",
        "start_date": "2026-01-01",
        "expiry_date": "2027-01-01",
        "premium_amount": 20000.0,
        "premium_frequency": "Annual",
        "policy_status": "ACTIVE",
        "parent_policy_id": None
    }])

    # 2 completed payments (10k, 5k) in Jan 2026, 1 void payment (5k), 1 reversed payment (2k)
    df_payments = pd.DataFrame([
        {
            "payment_id": 1,
            "policy_id": 10,
            "client_id": 1,
            "payment_date": "2026-01-10",
            "payment_amount": 10000.0,
            "payment_mode": "UPI",
            "payment_status": "COMPLETED",
            "remark": "Part 1",
            "transaction_ref": "TXN-01"
        },
        {
            "payment_id": 2,
            "policy_id": 10,
            "client_id": 1,
            "payment_date": "2026-01-20",
            "payment_amount": 5000.0,
            "payment_mode": "Net Banking",
            "payment_status": "COMPLETED",
            "remark": "Part 2",
            "transaction_ref": "TXN-02"
        },
        {
            "payment_id": 3,
            "policy_id": 10,
            "client_id": 1,
            "payment_date": "2026-01-25",
            "payment_amount": 5000.0,
            "payment_mode": "Cheque",
            "payment_status": "VOID",
            "remark": "Bounced cheque",
            "transaction_ref": "CHQ-01"
        },
        {
            "payment_id": 4,
            "policy_id": 10,
            "client_id": 1,
            "payment_date": "2026-01-28",
            "payment_amount": 2000.0,
            "payment_mode": "Debit Card",
            "payment_status": "REVERSED",
            "remark": "Gateway refund",
            "transaction_ref": "TXN-04"
        }
    ])

    res = transform_data(df_clients, df_policies, df_payments, "TEST-FIN-01", as_of_date=date(2026, 11, 4))

    assert len(res.monthly_summary) == 1
    m_row = res.monthly_summary.iloc[0]

    assert m_row["year_num"] == 2026
    assert m_row["month_num"] == 1
    assert m_row["month_name"] == "January"

    # Only completed payments count toward net collected: 10000 + 5000 = 15000
    assert m_row["total_collected"] == 15000.0, "Void and reversed payments must NOT be added to total_collected"
    assert m_row["total_payments_count"] == 2, "Only COMPLETED count as valid collection transactions"

    # Void and reversed are tracked separately
    assert m_row["void_reversed_count"] == 2
    assert m_row["void_reversed_amount"] == 7000.0, "Voided and reversed amount must be 5000 + 2000 = 7000"
