
"""
Extraction module for Insurance Renewal Data Pipeline.
Reads real records from the operational database (insurance_db) into Pandas DataFrames.
"""

import logging
from typing import Tuple

import pandas as pd
from sqlalchemy import create_engine
from sqlalchemy.engine import URL

from etl.config import get_operational_db_config, DatabaseConfig

logger = logging.getLogger(__name__)


def get_connection(cfg: DatabaseConfig = None):
    """Creates a SQLAlchemy engine using operational database configuration."""
    if cfg is None:
        cfg = get_operational_db_config()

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


def extract_operational_data(
    cfg: DatabaseConfig = None,
) -> Tuple[pd.DataFrame, pd.DataFrame, pd.DataFrame]:
    """
    Extracts raw clients, policies, and payments from the operational database.

    Returns:
        Tuple of (df_clients, df_policies, df_payments)
    """
    if cfg is None:
        cfg = get_operational_db_config()

    logger.info(
        f"Connecting to operational database "
        f"[{cfg.database}] at {cfg.host}:{cfg.port}..."
    )

    engine = get_connection(cfg)

    try:
        logger.info("Extracting Client records...")
        clients_query = """
            SELECT client_id, client_name, dob, mobile_no, email,
                   address, city, join_date, nominee, nominee_relation, status
            FROM Client
            ORDER BY client_id ASC
        """
        df_clients = pd.read_sql(clients_query, engine)
        logger.info(f"Extracted {len(df_clients)} client record(s).")

        logger.info("Extracting Policy records...")
        policies_query = """
            SELECT policy_id, policy_number, client_id, policy_type,
                   start_date, expiry_date, premium_amount, premium_frequency,
                   policy_status, parent_policy_id
            FROM Policy
            ORDER BY policy_id ASC
        """
        df_policies = pd.read_sql(policies_query, engine)
        logger.info(f"Extracted {len(df_policies)} policy record(s).")

        logger.info("Extracting Payment records...")
        payments_query = """
            SELECT payment_id, policy_id, client_id, payment_date,
                   payment_amount, payment_mode, payment_status, remark, transaction_ref
            FROM Payment
            ORDER BY payment_id ASC
        """
        df_payments = pd.read_sql(payments_query, engine)
        logger.info(f"Extracted {len(df_payments)} payment record(s).")

        return df_clients, df_policies, df_payments

    except Exception as e:
        logger.error(
            f"Operational data extraction failed: {str(e)}",
            exc_info=True,
        )
        raise

    finally:
        engine.dispose()
