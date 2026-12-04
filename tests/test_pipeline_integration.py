"""
End-to-End Pipeline Integration Test (Mocking External MySQL Connections).
Verifies that extraction, transformation, and load calls execute seamlessly
without requiring an external running MySQL server instance.
"""

from unittest.mock import patch, MagicMock
from datetime import date
import pandas as pd
import pytest

from etl.pipeline import run_etl_pipeline

@pytest.fixture
def sample_operational_data():
    clients = pd.DataFrame([{
        "client_id": 1,
        "client_name": "Rajesh Sharma",
        "dob": "1985-04-12",
        "mobile_no": "9820123456",
        "email": "rajesh.sharma@example.com",
        "address": "402 Sunrise Heights, Andheri West",
        "city": "Mumbai",
        "join_date": "2021-01-15",
        "nominee": "Sunita Sharma",
        "nominee_relation": "Spouse",
        "status": "ACTIVE"
    }])

    policies = pd.DataFrame([{
        "policy_id": 1,
        "policy_number": "POL-LIFE-2021-001",
        "client_id": 1,
        "policy_type": "Life",
        "start_date": "2021-01-15",
        "expiry_date": "2026-11-20",
        "premium_amount": 15000.0,
        "premium_frequency": "Annual",
        "policy_status": "ACTIVE",
        "parent_policy_id": None
    }])

    payments = pd.DataFrame([{
        "payment_id": 1,
        "policy_id": 1,
        "client_id": 1,
        "payment_date": "2021-01-15",
        "payment_amount": 15000.0,
        "payment_mode": "Net Banking",
        "payment_status": "COMPLETED",
        "remark": "Initial premium",
        "transaction_ref": "TXN-001"
    }])

    return clients, policies, payments

def test_full_pipeline_dry_run(sample_operational_data):
    clients, policies, payments = sample_operational_data
    with patch("etl.pipeline.extract_operational_data", return_value=(clients, policies, payments)):
        result = run_etl_pipeline(as_of_date=date(2026, 11, 4), dry_run=True)

        assert result["status"] == "SUCCESS"
        assert result["extracted"]["total"] == 3
        assert result["accepted_records"] == 3
        assert result["rejected_records"] == 0
        assert result["renewal_risk_profiles"] == 1

def test_full_pipeline_with_mock_load(sample_operational_data):
    clients, policies, payments = sample_operational_data
    with patch("etl.pipeline.extract_operational_data", return_value=(clients, policies, payments)), \
         patch("etl.pipeline.load_data", return_value=5), \
         patch("etl.pipeline.log_pipeline_execution") as mock_log:

        result = run_etl_pipeline(as_of_date=date(2026, 11, 4), dry_run=False)

        assert result["status"] == "SUCCESS"
        assert result["loaded_records"] == 5
        mock_log.assert_called_once()
