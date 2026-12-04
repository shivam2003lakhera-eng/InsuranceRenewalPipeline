#!/usr/bin/env python3
"""
Insurance Renewal Data Pipeline - Single Execution Entry Point
Usage:
    python run_pipeline.py
    python run_pipeline.py --dry-run
    python run_pipeline.py --log-level DEBUG
"""

import argparse
import json
import logging
import sys
from datetime import date

from dotenv import load_dotenv

load_dotenv()

# Ensure root package resolution
from etl.pipeline import run_etl_pipeline

def setup_logging(log_level: str):
    """Sets up console formatting and logging levels."""
    numeric_level = getattr(logging, log_level.upper(), logging.INFO)
    logging.basicConfig(
        level=numeric_level,
        format="%(asctime)s [%(levelname)s] %(name)s - %(message)s",
        datefmt="%Y-%m-%d %H:%M:%S",
        handlers=[
            logging.StreamHandler(sys.stdout)
        ]
    )

def main():
    parser = argparse.ArgumentParser(
        description="Insurance Renewal & Analytics Data Pipeline - ETL Execution Entry Point"
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Extract & Transform only without writing to the reporting database"
    )
    parser.add_argument(
        "--log-level",
        default="INFO",
        choices=["DEBUG", "INFO", "WARNING", "ERROR"],
        help="Console logging verbosity"
    )
    parser.add_argument(
        "--as-of-date",
        type=str,
        default=None,
        help="Reference date for expiry calculation in YYYY-MM-DD format (defaults to current date)"
    )

    args = parser.parse_args()
    setup_logging(args.log_level)

    ref_date = None
    if args.as_of_date:
        try:
            ref_date = date.fromisoformat(args.as_of_date)
        except ValueError:
            print(f"Error: Invalid date format for --as-of-date: {args.as_of_date}. Expected YYYY-MM-DD.")
            sys.exit(1)

    result = run_etl_pipeline(as_of_date=ref_date, dry_run=args.dry_run)

    print("\n" + "=" * 60)
    print("PIPELINE EXECUTION SUMMARY")
    print("=" * 60)
    print(json.dumps(result, indent=2))
    print("=" * 60 + "\n")

    if result.get("status") == "FAILED":
        sys.exit(1)
    else:
        sys.exit(0)

if __name__ == "__main__":
    main()
