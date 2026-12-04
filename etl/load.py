
"""
Loading module for Insurance Renewal Data Pipeline.

Loads transformed data into the reporting star schema (insurance_reporting_db).

Guarantees idempotency via upsert logic (ON DUPLICATE KEY UPDATE) so repeated
runs do not create duplicate reporting records or modify operational data.
"""

import logging
from typing import Dict

import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

from etl.config import get_reporting_db_config, DatabaseConfig
from etl.transform import TransformResult

logger = logging.getLogger(__name__)


def get_reporting_connection(cfg: DatabaseConfig = None):
    """Creates a SQLAlchemy engine for the reporting database."""

    if cfg is None:
        cfg = get_reporting_db_config()

    connection_url = URL.create(
        drivername="mysql+pymysql",
        username=cfg.user,
        password=cfg.password,
        host=cfg.host,
        port=cfg.port,
        database=cfg.database,
        query={"charset": "utf8mb4"},
    )

    return create_engine(
        connection_url,
        pool_pre_ping=True,
        connect_args={"connect_timeout": 10},
    )


def load_data(
    result: TransformResult,
    execution_id: str,
    cfg: DatabaseConfig = None
) -> int:
    """
    Loads transformed datasets into the reporting database.

    Loading order:
        1. dim_client
        2. dim_policy
        3. fact_payment
        4. renewal_risk_analysis
        5. monthly_premium_summary
        6. data_quality_audit

    Returns:
        Total number of records processed by the loading operations.
    """

    if cfg is None:
        cfg = get_reporting_db_config()

    logger.info(
        f"Connecting to reporting database "
        f"[{cfg.database}] at {cfg.host}:{cfg.port}..."
    )

    engine = get_reporting_connection(cfg)
    total_loaded = 0

    try:
        # engine.begin() manages the transaction.
        # It commits on success and rolls back on failure.
        with engine.begin() as conn:

            # -------------------------------------------------------------
            # 1. LOAD DIM_CLIENT
            # -------------------------------------------------------------

            logger.info(
                f"Loading {len(result.dim_clients)} record(s) into dim_client..."
            )

            sql_client = """
                INSERT INTO dim_client
                (client_id, client_name, dob, age, mobile_no, email,
                 address, city, join_date, tenure_months, status)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                ON DUPLICATE KEY UPDATE
                    client_name = VALUES(client_name),
                    dob = VALUES(dob),
                    age = VALUES(age),
                    mobile_no = VALUES(mobile_no),
                    email = VALUES(email),
                    address = VALUES(address),
                    city = VALUES(city),
                    join_date = VALUES(join_date),
                    tenure_months = VALUES(tenure_months),
                    status = VALUES(status)
            """

            for _, r in result.dim_clients.iterrows():
                conn.exec_driver_sql(sql_client, (
                    int(r["client_id"]),
                    r["client_name"],
                    r["dob"],
                    r["age"],
                    r["mobile_no"],
                    r["email"],
                    r["address"],
                    r["city"],
                    r["join_date"],
                    int(r["tenure_months"]),
                    r["status"],
                ))

                total_loaded += 1

            # Fetch client_id -> client_key
            client_result = conn.exec_driver_sql(
                "SELECT client_id, client_key FROM dim_client"
            )

            client_key_map: Dict[int, int] = {
                row["client_id"]: row["client_key"]
                for row in client_result.mappings().all()
            }

            # -------------------------------------------------------------
            # 2. LOAD DIM_POLICY
            # -------------------------------------------------------------

            logger.info(
                f"Loading {len(result.dim_policies)} record(s) into dim_policy..."
            )

            sql_policy = """
                INSERT INTO dim_policy
                (policy_id, policy_number, client_id, policy_type,
                 start_date, expiry_date, premium_amount, premium_frequency,
                 policy_status, parent_policy_id, renewal_cycle,
                 days_to_expiry, is_expiring_30_days, is_expired)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                ON DUPLICATE KEY UPDATE
                    policy_number = VALUES(policy_number),
                    client_id = VALUES(client_id),
                    policy_type = VALUES(policy_type),
                    start_date = VALUES(start_date),
                    expiry_date = VALUES(expiry_date),
                    premium_amount = VALUES(premium_amount),
                    premium_frequency = VALUES(premium_frequency),
                    policy_status = VALUES(policy_status),
                    parent_policy_id = VALUES(parent_policy_id),
                    renewal_cycle = VALUES(renewal_cycle),
                    days_to_expiry = VALUES(days_to_expiry),
                    is_expiring_30_days = VALUES(is_expiring_30_days),
                    is_expired = VALUES(is_expired)
            """

            for _, r in result.dim_policies.iterrows():

                parent_val = (
                    int(r["parent_policy_id"])
                    if pd.notna(r["parent_policy_id"])
                    and r["parent_policy_id"]
                    else None
                )

                conn.exec_driver_sql(sql_policy, (
                    int(r["policy_id"]),
                    r["policy_number"],
                    int(r["client_id"]),
                    r["policy_type"],
                    r["start_date"],
                    r["expiry_date"],
                    float(r["premium_amount"]),
                    r["premium_frequency"],
                    r["policy_status"],
                    parent_val,
                    int(r["renewal_cycle"]),
                    int(r["days_to_expiry"]),
                    bool(r["is_expiring_30_days"]),
                    bool(r["is_expired"]),
                ))

                total_loaded += 1

            # Fetch policy_id -> policy_key
            policy_result = conn.exec_driver_sql(
                "SELECT policy_id, policy_key FROM dim_policy"
            )

            policy_key_map: Dict[int, int] = {
                row["policy_id"]: row["policy_key"]
                for row in policy_result.mappings().all()
            }

            # -------------------------------------------------------------
            # 3. LOAD FACT_PAYMENT
            # -------------------------------------------------------------

            logger.info(
                f"Loading {len(result.fact_payments)} record(s) into fact_payment..."
            )

            sql_payment = """
                INSERT INTO fact_payment
                (payment_id, client_key, policy_key, client_id, policy_id,
                 payment_date, payment_year, payment_month, payment_amount,
                 payment_mode, payment_status, remark, transaction_ref,
                 is_valid_collection)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                ON DUPLICATE KEY UPDATE
                    client_key = VALUES(client_key),
                    policy_key = VALUES(policy_key),
                    payment_date = VALUES(payment_date),
                    payment_year = VALUES(payment_year),
                    payment_month = VALUES(payment_month),
                    payment_amount = VALUES(payment_amount),
                    payment_mode = VALUES(payment_mode),
                    payment_status = VALUES(payment_status),
                    remark = VALUES(remark),
                    transaction_ref = VALUES(transaction_ref),
                    is_valid_collection = VALUES(is_valid_collection)
            """

            for _, r in result.fact_payments.iterrows():

                cid = int(r["client_id"])
                pid = int(r["policy_id"])

                ckey = client_key_map.get(cid)
                pkey = policy_key_map.get(pid)

                if ckey is None or pkey is None:
                    logger.warning(
                        f"Skipping fact_payment row {r['payment_id']}: "
                        f"missing surrogate key mapping "
                        f"(client_key={ckey}, policy_key={pkey})"
                    )
                    continue

                conn.exec_driver_sql(sql_payment, (
                    int(r["payment_id"]),
                    ckey,
                    pkey,
                    cid,
                    pid,
                    r["payment_date"],
                    int(r["payment_year"]),
                    int(r["payment_month"]),
                    float(r["payment_amount"]),
                    r["payment_mode"],
                    r["payment_status"],
                    r["remark"],
                    r["transaction_ref"],
                    bool(r["is_valid_collection"]),
                ))

                total_loaded += 1

            # -------------------------------------------------------------
            # 4. LOAD RENEWAL_RISK_ANALYSIS
            # -------------------------------------------------------------

            logger.info(
                f"Loading {len(result.renewal_risk)} record(s) "
                f"into renewal_risk_analysis..."
            )

            sql_risk = """
                INSERT INTO renewal_risk_analysis
                (policy_id, policy_number, client_id, client_name, policy_type,
                 expiry_date, days_until_expiry, payment_compliance_ratio,
                 missed_payments_count, risk_score, risk_level, risk_factors,
                 recommended_action, assessed_at)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                ON DUPLICATE KEY UPDATE
                    policy_number = VALUES(policy_number),
                    client_name = VALUES(client_name),
                    policy_type = VALUES(policy_type),
                    expiry_date = VALUES(expiry_date),
                    days_until_expiry = VALUES(days_until_expiry),
                    payment_compliance_ratio = VALUES(payment_compliance_ratio),
                    missed_payments_count = VALUES(missed_payments_count),
                    risk_score = VALUES(risk_score),
                    risk_level = VALUES(risk_level),
                    risk_factors = VALUES(risk_factors),
                    recommended_action = VALUES(recommended_action),
                    assessed_at = VALUES(assessed_at)
            """

            for _, r in result.renewal_risk.iterrows():

                conn.exec_driver_sql(sql_risk, (
                    int(r["policy_id"]),
                    r["policy_number"],
                    int(r["client_id"]),
                    r["client_name"],
                    r["policy_type"],
                    r["expiry_date"],
                    int(r["days_until_expiry"]),
                    float(r["payment_compliance_ratio"]),
                    int(r["missed_payments_count"]),
                    float(r["risk_score"]),
                    r["risk_level"],
                    r["risk_factors"],
                    r["recommended_action"],
                    r["assessed_at"],
                ))

                total_loaded += 1

            # -------------------------------------------------------------
            # 5. LOAD MONTHLY_PREMIUM_SUMMARY
            # -------------------------------------------------------------

            logger.info(
                f"Loading {len(result.monthly_summary)} record(s) "
                f"into monthly_premium_summary..."
            )

            sql_monthly = """
                INSERT INTO monthly_premium_summary
                (year_num, month_num, month_name, total_collected,
                 total_payments_count, void_reversed_count,
                 void_reversed_amount, active_policies_count, updated_at)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)
                ON DUPLICATE KEY UPDATE
                    month_name = VALUES(month_name),
                    total_collected = VALUES(total_collected),
                    total_payments_count = VALUES(total_payments_count),
                    void_reversed_count = VALUES(void_reversed_count),
                    void_reversed_amount = VALUES(void_reversed_amount),
                    active_policies_count = VALUES(active_policies_count),
                    updated_at = VALUES(updated_at)
            """

            for _, r in result.monthly_summary.iterrows():

                conn.exec_driver_sql(sql_monthly, (
                    int(r["year_num"]),
                    int(r["month_num"]),
                    r["month_name"],
                    float(r["total_collected"]),
                    int(r["total_payments_count"]),
                    int(r["void_reversed_count"]),
                    float(r["void_reversed_amount"]),
                    int(r["active_policies_count"]),
                    r["updated_at"],
                ))

                total_loaded += 1

            # -------------------------------------------------------------
            # 6. LOAD DATA_QUALITY_AUDIT
            # -------------------------------------------------------------

            logger.info(
                f"Recording {len(result.data_quality_audit)} audit check(s) "
                f"in data_quality_audit..."
            )

            sql_audit = """
                INSERT INTO data_quality_audit
                (execution_id, check_category, table_name, record_id,
                 field_name, status, rejection_reason)
                VALUES (%s, %s, %s, %s, %s, %s, %s)
            """

            for _, r in result.data_quality_audit.iterrows():

                conn.exec_driver_sql(sql_audit, (
                    r["execution_id"],
                    r["check_category"],
                    r["table_name"],
                    r["record_id"],
                    r["field_name"],
                    r["status"],
                    r["rejection_reason"],
                ))

            total_loaded += len(result.data_quality_audit)

        # Transaction has committed successfully after exiting engine.begin().
        logger.info(
            f"Reporting database successfully committed "
            f"{total_loaded} record(s)."
        )

        return total_loaded

    except Exception as e:
        # engine.begin() automatically rolls back on exceptions.
        logger.error(
            f"Failed to load data into reporting database: {str(e)}",
            exc_info=True,
        )
        raise

    finally:
        engine.dispose()


def log_pipeline_execution(
    execution_id: str,
    start_time,
    end_time,
    duration: float,
    extracted_counts: tuple,
    accepted: int,
    rejected: int,
    loaded: int,
    status: str,
    error_message: str = None,
    cfg: DatabaseConfig = None
):
    """Writes execution telemetry into etl_pipeline_log."""

    if cfg is None:
        cfg = get_reporting_db_config()

    engine = None

    try:
        engine = get_reporting_connection(cfg)

        with engine.begin() as conn:

            sql = """
                INSERT INTO etl_pipeline_log
                (execution_id, start_time, end_time, duration_seconds,
                 extracted_clients, extracted_policies, extracted_payments,
                 accepted_records, rejected_records, loaded_records,
                 status, error_message, log_details)
                VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
                ON DUPLICATE KEY UPDATE
                    end_time = VALUES(end_time),
                    duration_seconds = VALUES(duration_seconds),
                    status = VALUES(status),
                    error_message = VALUES(error_message)
            """

            ext_c, ext_p, ext_pay = extracted_counts

            log_summary = (
                f"Execution {execution_id}: {status}. "
                f"Extracted={ext_c + ext_p + ext_pay}, "
                f"Accepted={accepted}, Rejected={rejected}, Loaded={loaded}"
            )

            conn.exec_driver_sql(sql, (
                execution_id,
                start_time,
                end_time,
                duration,
                ext_c,
                ext_p,
                ext_pay,
                accepted,
                rejected,
                loaded,
                status,
                error_message,
                log_summary,
            ))

    except Exception as e:
        logger.warning(
            f"Could not persist pipeline log to database: {e}"
        )

    finally:
        if engine is not None:
            engine.dispose()
