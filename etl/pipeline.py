"""
Orchestration pipeline module.
Coordinates end-to-end execution:
Extract (operational DB) -> Transform (validation, risk scoring, aggregations) -> Load (reporting DB).
"""

import logging
import sys
import time
import uuid
from datetime import datetime
from typing import Dict, Any

from etl.config import get_operational_db_config, get_reporting_db_config
from etl.extract import extract_operational_data
from etl.transform import transform_data
from etl.load import load_data, log_pipeline_execution

logger = logging.getLogger("InsuranceRenewalPipeline.ETL")

def run_etl_pipeline(as_of_date=None, dry_run: bool = False) -> Dict[str, Any]:
    """
    Executes the full Insurance Renewal Data Pipeline.

    Args:
        as_of_date: Reference date for expiry and age calculations (defaults to current date).
        dry_run: If True, executes extraction and transformation without loading into reporting DB.

    Returns:
        Dictionary summarizing execution metrics and status.
    """
    start_time = datetime.now()
    execution_id = f"EXEC-{datetime.now().strftime('%Y%m%d-%H%M%S')}-{uuid.uuid4().hex[:6]}"

    logger.info("=" * 70)
    logger.info(f"STARTING INSURANCE RENEWAL DATA PIPELINE [{execution_id}]")
    logger.info(f"Timestamp: {start_time.isoformat()}")
    logger.info(f"Dry Run Mode: {dry_run}")
    logger.info("=" * 70)

    extracted_counts = (0, 0, 0)
    accepted_count = 0
    rejected_count = 0
    loaded_count = 0
    status = "RUNNING"
    error_message = None

    try:
        # Step 1: Extract from Operational Database
        logger.info("[STEP 1/3] Extracting Operational Data...")
        df_clients, df_policies, df_payments = extract_operational_data()
        extracted_counts = (len(df_clients), len(df_policies), len(df_payments))
        total_extracted = sum(extracted_counts)
        logger.info(f"[EXTRACT COMPLETE] Clients: {len(df_clients)}, Policies: {len(df_policies)}, Payments: {len(df_payments)}")

        # Step 2: Transform, Cleanse, Score Renewal Risk & Aggregate
        logger.info("[STEP 2/3] Transforming Data & Calculating Renewal Risk...")
        transform_result = transform_data(
            df_clients_raw=df_clients,
            df_policies_raw=df_policies,
            df_payments_raw=df_payments,
            execution_id=execution_id,
            as_of_date=as_of_date,
        )

        accepted_count = (
            len(transform_result.dim_clients)
            + len(transform_result.dim_policies)
            + len(transform_result.fact_payments)
        )
        rejected_count = len(transform_result.rejected_records)
        logger.info(f"[TRANSFORM COMPLETE] Accepted: {accepted_count}, Rejected: {rejected_count}")

        # Step 3: Load into Reporting Star Schema
        if dry_run:
            logger.info("[STEP 3/3] DRY RUN active - skipping reporting DB load.")
            loaded_count = 0
            status = "SUCCESS" if rejected_count == 0 else "COMPLETED_WITH_ISSUES"
        else:
            logger.info("[STEP 3/3] Loading into Reporting Database (insurance_reporting_db)...")
            loaded_count = load_data(transform_result, execution_id)
            status = "SUCCESS" if rejected_count == 0 else "COMPLETED_WITH_ISSUES"

        end_time = datetime.now()
        duration = round((end_time - start_time).total_seconds(), 2)

        # Log pipeline execution telemetry
        if not dry_run:
            log_pipeline_execution(
                execution_id=execution_id,
                start_time=start_time,
                end_time=end_time,
                duration=duration,
                extracted_counts=extracted_counts,
                accepted=accepted_count,
                rejected=rejected_count,
                loaded=loaded_count,
                status=status,
                error_message=None
            )

        logger.info("=" * 70)
        logger.info(f"ETL PIPELINE EXECUTION FINISHED: {status}")
        logger.info(f"Duration: {duration}s | Extracted: {total_extracted} | Loaded: {loaded_count} | Rejected: {rejected_count}")
        logger.info("=" * 70)

        return {
            "execution_id": execution_id,
            "status": status,
            "start_time": start_time.isoformat(),
            "end_time": end_time.isoformat(),
            "duration_seconds": duration,
            "extracted": {
                "clients": extracted_counts[0],
                "policies": extracted_counts[1],
                "payments": extracted_counts[2],
                "total": total_extracted
            },
            "accepted_records": accepted_count,
            "rejected_records": rejected_count,
            "loaded_records": loaded_count,
            "renewal_risk_profiles": len(transform_result.renewal_risk),
            "monthly_aggregations": len(transform_result.monthly_summary),
            "error_message": None
        }

    except Exception as e:
        end_time = datetime.now()
        duration = round((end_time - start_time).total_seconds(), 2)
        status = "FAILED"
        error_message = str(e)

        logger.error(f"[ETL PIPELINE FAILED] {error_message}", exc_info=True)

        if not dry_run:
            log_pipeline_execution(
                execution_id=execution_id,
                start_time=start_time,
                end_time=end_time,
                duration=duration,
                extracted_counts=extracted_counts,
                accepted=accepted_count,
                rejected=rejected_count,
                loaded=loaded_count,
                status=status,
                error_message=error_message
            )

        return {
            "execution_id": execution_id,
            "status": status,
            "start_time": start_time.isoformat(),
            "end_time": end_time.isoformat(),
            "duration_seconds": duration,
            "error_message": error_message,
        }
