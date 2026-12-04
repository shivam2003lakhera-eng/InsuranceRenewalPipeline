
import os
from dataclasses import dataclass
from dotenv import load_dotenv

# Load environment variables from the project-root .env file.
load_dotenv()


# ============================================================
# DATA VALIDATION RULES
# ============================================================

VALID_POLICY_TYPES = {
    "LIFE",
    "HEALTH",
    "MOTOR",
    "TRAVEL",
    "PROPERTY",
}

VALID_FREQUENCIES = {
    "MONTHLY",
    "QUARTERLY",
    "HALF_YEARLY",
    "YEARLY",
}

VALID_CLIENT_STATUSES = {
    "ACTIVE",
    "INACTIVE",
}

VALID_POLICY_STATUSES = {
    "ACTIVE",
    "EXPIRED",
    "CANCELLED",
    "LAPSED",
}

VALID_PAYMENT_STATUSES = {
    "COMPLETED",
    "PENDING",
    "FAILED",
}

VALID_PAYMENT_MODES = {
    "CASH",
    "CARD",
    "UPI",
    "BANK_TRANSFER",
    "CHEQUE",
    "NET_BANKING",
}

# Renewal risk analysis configuration
RENEWAL_LOOKAHEAD_DAYS = 90
CRITICAL_RENEWAL_DAYS = 30


# ============================================================
# ENVIRONMENT VARIABLE HELPERS
# ============================================================

def _required_env(name: str) -> str:
    """Return a required environment variable or raise an error."""
    value = os.getenv(name)

    if not value or not value.strip():
        raise ValueError(
            f"Required environment variable '{name}' is missing. "
            "Configure it in your .env file."
        )

    return value.strip()


def _env_or_default(name: str, default: str) -> str:
    """Read an optional environment variable with a default."""
    value = os.getenv(name)

    if value and value.strip():
        return value.strip()

    return default


def _get_database_password(primary_name: str) -> str:
    """Read a database password without using a hardcoded fallback."""
    value = os.getenv(primary_name) or os.getenv("DB_PASSWORD")

    if not value or not value.strip():
        raise ValueError(
            f"Database password is missing. Set {primary_name} "
            "or DB_PASSWORD in your environment."
        )

    return value.strip()


# ============================================================
# DATABASE CONFIGURATION
# ============================================================

@dataclass(frozen=True)
class DatabaseConfig:
    host: str
    port: int
    user: str
    password: str
    database: str


def get_operational_db_config() -> DatabaseConfig:
    """Configuration for the operational transactional database."""

    return DatabaseConfig(
        host=_env_or_default("OPERATIONAL_DB_HOST", "localhost"),
        port=int(_env_or_default("OPERATIONAL_DB_PORT", "3306")),
        user=_env_or_default("OPERATIONAL_DB_USER", "root"),
        password=_get_database_password("OPERATIONAL_DB_PASSWORD"),
        database=_env_or_default(
            "OPERATIONAL_DB_NAME",
            "insurance_db",
        ),
    )


def get_reporting_db_config() -> DatabaseConfig:
    """Configuration for the reporting analytical database."""

    return DatabaseConfig(
        host=_env_or_default("REPORTING_DB_HOST", "localhost"),
        port=int(_env_or_default("REPORTING_DB_PORT", "3306")),
        user=_env_or_default("REPORTING_DB_USER", "root"),
        password=_get_database_password("REPORTING_DB_PASSWORD"),
        database=_env_or_default(
            "REPORTING_DB_NAME",
            "insurance_reporting_db",
        ),
    )


# ============================================================
# PIPELINE EXECUTION SETTINGS
# ============================================================

ETL_LOG_LEVEL = _env_or_default("ETL_LOG_LEVEL", "INFO").upper()

ETL_BATCH_SIZE = int(
    _env_or_default("ETL_BATCH_SIZE", "1000")
)
