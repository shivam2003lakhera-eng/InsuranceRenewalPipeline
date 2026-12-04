"""
Unit tests for ETL Transformation, Data Cleansing, Validation & Quality Audit Rules.
"""

from datetime import date
import pandas as pd
import pytest

from etl.transform import transform_data, clean_string, calculate_age, calculate_tenure_months

def test_clean_string():
    assert clean_string("  Rajesh Sharma  ") == "Rajesh Sharma"
    assert clean_string(None) == ""
    assert clean_string(float("nan")) == ""

def test_calculate_age():
    ref_date = date(2026, 11, 4)
    dob = date(1990, 5, 10)
    assert calculate_age(dob, ref_date) == 36

    dob_later_this_year = date(1990, 12, 1)
    assert calculate_age(dob_later_this_year, ref_date) == 35

def test_calculate_tenure_months():
    ref_date = date(2026, 11, 4)
    join_date = date(2024, 11, 4)
    assert calculate_tenure_months(join_date, ref_date) == 24

def test_client_validation_and_rejection():
    # Setup sample clients with 1 valid and 3 invalid records
    df_clients = pd.DataFrame([
        {
            "client_id": 1,
            "client_name": "Valid Client",
            "dob": "1990-01-01",
            "mobile_no": "9820123456",
            "email": "valid@example.com",
            "address": "123 Street",
            "city": "Mumbai",
            "join_date": "2022-01-01",
            "nominee": "Nominee",
            "nominee_relation": "Spouse",
            "status": "ACTIVE"
        },
        {
            "client_id": 2,
            "client_name": "", # Missing name -> Reject
            "dob": "1992-05-05",
            "mobile_no": "9820123457",
            "email": "empty.name@example.com",
            "address": "456 Street",
            "city": "Delhi",
            "join_date": "2022-01-01",
            "nominee": "Nominee",
            "nominee_relation": "Spouse",
            "status": "ACTIVE"
        },
        {
            "client_id": 3,
            "client_name": "Bad Phone",
            "dob": "1995-05-05",
            "mobile_no": "12345", # Invalid length -> Reject
            "email": "bad.phone@example.com",
            "address": "789 Street",
            "city": "Pune",
            "join_date": "2022-01-01",
            "nominee": "Nominee",
            "nominee_relation": "Spouse",
            "status": "ACTIVE"
        },
        {
            "client_id": 4,
            "client_name": "Duplicate Phone",
            "dob": "1993-03-03",
            "mobile_no": "9820123456", # Duplicate of client 1 -> Reject
            "email": "dup@example.com",
            "address": "101 Street",
            "city": "Mumbai",
            "join_date": "2022-01-01",
            "nominee": "Nominee",
            "nominee_relation": "Spouse",
            "status": "ACTIVE"
        }
    ])

    df_policies = pd.DataFrame([])
    df_payments = pd.DataFrame([])

    res = transform_data(df_clients, df_policies, df_payments, "TEST-EXEC-01", as_of_date=date(2026, 11, 4))

    assert len(res.dim_clients) == 1, "Only 1 valid client should be accepted"
    assert res.dim_clients.iloc[0]["client_id"] == 1
    assert len(res.rejected_records) == 3, "3 clients should be rejected"

def test_policy_referential_integrity_and_date_logic():
    df_clients = pd.DataFrame([{
        "client_id": 10,
        "client_name": "Anita Rao",
        "dob": "1988-06-15",
        "mobile_no": "9876501234",
        "email": "anita@example.com",
        "address": "Marine Drive",
        "city": "Mumbai",
        "join_date": "2021-01-01",
        "nominee": "Raj",
        "nominee_relation": "Spouse",
        "status": "ACTIVE"
    }])

    df_policies = pd.DataFrame([
        {
            "policy_id": 101,
            "policy_number": "POL-VALID-1",
            "client_id": 10, # Valid FK
            "policy_type": "Life",
            "start_date": "2025-01-01",
            "expiry_date": "2026-01-01",
            "premium_amount": 10000.0,
            "premium_frequency": "Annual",
            "policy_status": "ACTIVE",
            "parent_policy_id": None
        },
        {
            "policy_id": 102,
            "policy_number": "POL-ORPHAN-2",
            "client_id": 999, # Non-existent client -> Reject
            "policy_type": "Health",
            "start_date": "2025-01-01",
            "expiry_date": "2026-01-01",
            "premium_amount": 5000.0,
            "premium_frequency": "Annual",
            "policy_status": "ACTIVE",
            "parent_policy_id": None
        },
        {
            "policy_id": 103,
            "policy_number": "POL-INVERTED-DATE",
            "client_id": 10,
            "policy_type": "Term",
            "start_date": "2026-01-01",
            "expiry_date": "2025-01-01", # Expiry earlier than start -> Reject
            "premium_amount": 7500.0,
            "premium_frequency": "Annual",
            "policy_status": "ACTIVE",
            "parent_policy_id": None
        },
        {
            "policy_id": 104,
            "policy_number": "POL-ZERO-PREM",
            "client_id": 10,
            "policy_type": "Motor",
            "start_date": "2025-01-01",
            "expiry_date": "2026-01-01",
            "premium_amount": -50.0, # Negative amount -> Reject
            "premium_frequency": "Annual",
            "policy_status": "ACTIVE",
            "parent_policy_id": None
        }
    ])

    df_payments = pd.DataFrame([])

    res = transform_data(df_clients, df_policies, df_payments, "TEST-EXEC-02", as_of_date=date(2026, 11, 4))

    assert len(res.dim_policies) == 1, "Only 1 valid policy should be accepted"
    assert res.dim_policies.iloc[0]["policy_id"] == 101
    assert len(res.rejected_records) == 3
