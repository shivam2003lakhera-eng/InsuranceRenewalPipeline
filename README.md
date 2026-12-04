# Insurance Renewal & Analytics Data Pipeline

> **A Production-Grade Full-Stack Enterprise Application Integrating Java Servlets, JSP, JDBC, MySQL, and a Python Pandas ETL Data Pipeline.**
> *Designed for real-world enterprise operations, academic project defense (MCA/B.Tech), and technical interviews.*

---

## 📌 Executive Summary

The **Insurance Renewal & Analytics Data Pipeline** provides an end-to-end operational and analytical platform for insurance lifecycle management. It bridges the gap between high-concurrency transactional processing (OLTP) and analytical decision intelligence (OLAP) using a decoupled two-tier architecture:

1. **Transactional Core (Java EE 10 / Tomcat / MySQL)**:
   - Administrator authentication with cryptographic PBKDF2/SHA-256 salted password hashing.
   - Session protection filter (`AuthFilter`) and secure logout.
   - Client lifecycle management with `ACTIVE` / `INACTIVE` status tracking (strict soft-deletion).
   - Policy issuance, multi-criteria search, cancellation, and **atomic transactional policy renewal** linking new policies to predecessor records via `parent_policy_id`.
   - Payment processing with full financial audit preservation (`COMPLETED`, `PENDING`, `FAILED`, `VOID`, `REVERSED`).
   - Live operational dashboard backed by `insurance_db`.

2. **Analytical Intelligence (Python / Pandas / Star Schema)**:
   - High-throughput Extract-Transform-Load (ETL) pipeline extracting transactional records from `insurance_db`.
   - Automated data cleansing, referential integrity verification, and duplicate detection.
   - Explicit segregation of accepted vs. rejected records with diagnostic audit trails in `data_quality_audit`.
   - Automated **Multi-factor Renewal Risk Scoring Model** (0–100 score; `LOW`, `MEDIUM`, `HIGH`, `CRITICAL` risk tiers) recommending retention actions.
   - Monthly premium collection aggregations and churn forecast.
   - Idempotent upsert loading (`ON DUPLICATE KEY UPDATE`) into `insurance_reporting_db` star schema (`dim_client`, `dim_policy`, `fact_payment`).
   - Pipeline execution telemetry and audit logging (`etl_pipeline_log`).

3. **Integrated Analytical Reporting (Java JSP & Servlets)**:
   - `ReportsServlet` and `RenewalAnalyticsServlet` directly query `insurance_reporting_db` to render real data-driven dashboards, removing all placeholder demonstration data.

---

## 🏗️ System Architecture

```
+-------------------------------------------------------------------------+
|                  JAVA EE WEB APPLICATION (Tomcat 10+)                   |
|                                                                         |
|  [login.html] -> [LoginServlet] (PBKDF2 Salted Authentication)          |
|                         |                                               |
|                    [AuthFilter] (Session Guard)                         |
|                         |                                               |
|  +----------------------+----------------------+---------------------+  |
|  |                      |                      |                     |  |
|  v                      v                      v                     v  |
| [ClientServlet]  [PolicyServlet]       [PaymentServlet]     [Search]    |
| (Active/Inactive) (Atomic Renewal)     (VOID/REVERSED)                  |
+-------------------------+-----------------------------------------------+
                          | (JDBC Connection via DBConnection.java)
                          v
         +---------------------------------+
         |   OPERATIONAL DATABASE (OLTP)   |
         |         insurance_db            |
         |  - admin                        |
         |  - Client (status check)        |
         |  - Policy (parent_policy_id)    |
         |  - Payment (VOID/REVERSED)      |
         +---------------------------------+
                          |
                          | (Extract: pyMySQL / Pandas)
                          v
+-------------------------------------------------------------------------+
|                    PYTHON ETL ENGINE (run_pipeline.py)                  |
|                                                                         |
|  1. EXTRACT:   Bulk fetch raw records from insurance_db                 |
|  2. TRANSFORM: String trimming, phone/email validation, duplicate      |
|                detection, date logic checks, referential integrity.     |
|                Calculates Renewal Risk (0-100) & Monthly Collections.   |
|                Segregates Accepted vs. Rejected rows with reasons.      |
|  3. LOAD:      Idempotent upsert into Star Schema (ON DUPLICATE KEY)    |
|                Telemetric logging into etl_pipeline_log                 |
+-------------------------------------------------------------------------+
                          |
                          | (Load: Idempotent Star Schema Upsert)
                          v
         +-----------------------------------------+
         |     REPORTING DATABASE (OLAP/Star)      |
         |         insurance_reporting_db          |
         |  - dim_client     (Demographics & Age)  |
         |  - dim_policy     (Renewal Lineage)     |
         |  - fact_payment   (Financial Grain)     |
         |  - renewal_risk_analysis                |
         |  - monthly_premium_summary              |
         |  - data_quality_audit                   |
         |  - etl_pipeline_log                     |
         +-----------------------------------------+
                          ^
                          | (Read Analytical Intelligence via JDBC)
+-------------------------+-----------------------------------------------+
|  [RenewalAnalyticsServlet]            [ReportsServlet]                  |
|   -> RenewalAnalytics.jsp              -> Reports.jsp                   |
|   (Risk Breakdown & Churn Forecast)    (Monthly Trends, Audit Logs)     |
+-------------------------------------------------------------------------+
```

---

## 📂 Repository Directory Structure

```
InsuranceRenewalPipeline/
├── pom.xml                           # Maven project configuration (Jakarta EE 10, MySQL, JUnit 5)
├── requirements.txt                  # Python dependencies (pandas, pymysql, pytest, cryptography)
├── run_pipeline.py                   # Single Python execution entry point
├── run_pipeline.bat                  # One-click Windows batch execution script
├── schedule_pipeline.bat             # Windows Task Scheduler automation script
├── .env.example                      # Template for database credentials & environment variables
├── sql/
│   ├── 01_operational_schema.sql     # DDL: insurance_db (admin, Client, Policy, Payment)
│   ├── 02_operational_seed_data.sql  # DML: Realistic seed data with active/inactive/expiring records
│   ├── 03_reporting_schema.sql       # DDL: insurance_reporting_db (Star Schema dimensions & facts)
│   └── 04_sample_analytics_queries.sql # Analytical SQL verification queries
├── etl/
│   ├── __init__.py
│   ├── config.py                     # Environment configuration & validation rules
│   ├── extract.py                    # Database extraction routines
│   ├── transform.py                  # Cleansing, audit, renewal risk scoring, & aggregations
│   ├── load.py                       # Idempotent upsert into reporting star schema
│   └── pipeline.py                   # Orchestrator with execution telemetry
├── src/
│   ├── main/
│   │   ├── java/com/mycompany/insurancerenewalpipeline/
│   │   │   ├── AuthFilter.java       # Session security filter protecting servlets and JSPs
│   │   │   ├── DBConnection.java     # Centralized JDBC connection factory (Operational & Reporting)
│   │   │   ├── PasswordUtil.java     # PBKDF2/SHA-256 salted password hashing & verification
│   │   │   ├── Client.java           # Client entity model (status: ACTIVE/INACTIVE)
│   │   │   ├── ClientServlet.java    # Client controller (Add, edit, search, toggle status)
│   │   │   ├── Policy.java           # Policy entity model (parentPolicyId, renewal state)
│   │   │   ├── PolicyServlet.java    # Policy controller (Atomic renewal transaction, cancel, edit)
│   │   │   ├── Payment.java          # Payment entity model (VOID/REVERSED tracking)
│   │   │   ├── PaymentServlet.java   # Payment controller (Non-destructive void/reverse, history)
│   │   │   ├── DashboardServlet.java # Operational dashboard metrics controller
│   │   │   ├── ReportsServlet.java   # Reporting star schema analytics controller
│   │   │   ├── RenewalAnalyticsServlet.java # Renewal risk & churn prediction controller
│   │   │   ├── SearchServlet.java    # Multi-criteria policy & client search controller
│   │   │   └── LogoutServlet.java    # Session termination controller
│   │   └── webapp/
│   │       ├── login.html            # Responsive admin login interface
│   │       ├── Dashboard.jsp         # Operational dashboard UI
│   │       ├── Client.jsp            # Client directory with active/inactive toggle
│   │       ├── Policy.jsp            # Policy management with modal renewal flow
│   │       ├── Payment.jsp           # Payment transaction entry & history table
│   │       ├── RenewalAnalytics.jsp  # Risk distribution & retention actions table
│   │       ├── Reports.jsp           # Monthly collections, expiring policies, & audit logs
│   │       ├── Search.jsp            # Multi-criteria search interface
│   │       └── WEB-INF/
│   │           ├── web.xml           # Deployment descriptor
│   │           └── navbar.jsp        # Reusable navigation component
│   └── test/java/com/mycompany/insurancerenewalpipeline/
│       ├── PasswordUtilTest.java     # Tests for PBKDF2 hashing, salt uniqueness, legacy verification
│       ├── ClientModelTest.java      # Tests for client status toggle & active checks
│       ├── PolicyRenewalModelTest.java # Tests for parent_policy_id renewal tracking
│       └── PaymentModelTest.java     # Tests for VOID/REVERSED transaction evaluation
├── tests/
│   ├── test_transform.py             # Data cleansing, validation, rejection logic tests
│   ├── test_renewal_risk.py          # Risk algorithm, score weights, & prescriptive action tests
│   ├── test_monthly_summary.py       # Financial aggregation & void exclusion tests
│   ├── test_idempotency.py           # Repeatable upsert idempotency tests
│   └── test_pipeline_integration.py  # End-to-end extraction/transformation integration tests
└── docs/
    ├── ARCHITECTURE.md               # Detailed architectural specification & design decisions
    ├── PIPELINE_WORKFLOW.md          # ETL data flow, transformation formulas & data dictionaries
    └── MCA_INTERVIEW_GUIDE.md        # Technical interview questions, viva guide & defense points
```

---

## 🚀 Setup & Execution Instructions

### Prerequisites
1. **Java Development Kit (JDK 11 or 17)**
2. **Apache Maven 3.8+**
3. **Apache Tomcat 10+** (Jakarta EE 10 servlet container)
4. **MySQL Server 8.0+**
5. **Python 3.9+** with `pip`

---

### Step 1: Database Setup (MySQL)

Open your MySQL command line client or MySQL Workbench:

```bash
# 1. Create and populate the operational transactional database
mysql -u root -p < sql/01_operational_schema.sql
mysql -u root -p < sql/02_operational_seed_data.sql

# 2. Create the analytical reporting star schema database
mysql -u root -p < sql/03_reporting_schema.sql
```

- **Username:** Configured during database setup.

---

### Step 2: Configure Environment Variables

Copy `.env.example` to `.env` (or set environment variables in your system):

```bash
cp .env.example .env
```

If your MySQL password differs from the configured value, update the database credentials in your local .env file.
```env
OPERATIONAL_DB_HOST=localhost
OPERATIONAL_DB_PORT=3306
OPERATIONAL_DB_USER=root
OPERATIONAL_DB_PASSWORD=your_password
OPERATIONAL_DB_NAME=insurance_db

REPORTING_DB_HOST=localhost
REPORTING_DB_PORT=3306
REPORTING_DB_USER=root
REPORTING_DB_PASSWORD=your_password
REPORTING_DB_NAME=insurance_reporting_db
```

---

### Step 3: Run the Python ETL Pipeline

1. **Install Python dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

2. **Run the ETL Pipeline:**
   - **On Linux/macOS:**
     ```bash
     python run_pipeline.py
     ```
   - **On Windows:**
     Double click `run_pipeline.bat` or run:
     ```cmd
     run_pipeline.bat
     ```

3. **CLI Options:**
   ```bash
   # Dry run (Extract & Transform only, without modifying reporting DB)
   python run_pipeline.py --dry-run

   # Verbose debug logging
   python run_pipeline.py --log-level DEBUG

   # Simulate execution as of a specific date
   python run_pipeline.py --as-of-date 2026-11-15
   ```

4. **Verify Reporting Data:**
   Run the verification SQL script to view the populated star schema:
   ```bash
   mysql -u root -p < sql/04_sample_analytics_queries.sql
   ```

---

### Step 4: Build and Deploy the Java Web Application

1. **Compile and Package WAR:**
   ```bash
   mvn clean package
   ```
   This generates `target/InsuranceRenewalPipeline-1.0-SNAPSHOT.war`.

2. **Deploy to Apache Tomcat 10+:**
   - Copy `target/InsuranceRenewalPipeline-1.0-SNAPSHOT.war` into your Tomcat `webapps/` folder.
   - Or in NetBeans/IntelliJ/Eclipse, click **Run Project** configured with Tomcat 10.

3. **Access the Portal:**
   Navigate in your browser to:
   ```
   http://localhost:8080/InsuranceRenewalPipeline-1.0-SNAPSHOT/
   ```
   Log in using the admin account configured in your database.
---

## 🧪 Testing & Verification

### Running Java Unit Tests (Maven / JUnit 5)
```bash
mvn test
```
**Results:**
- `PasswordUtilTest`: 4 tests passed (PBKDF2 hashing, random salt uniqueness, legacy plaintext fallback, input validation).
- `ClientModelTest`: 3 tests passed (Active/inactive status logic, default status, encapsulation).
- `PolicyRenewalModelTest`: 2 tests passed (Renewal lineage, parent_policy_id mapping, status state transitions).
- `PaymentModelTest`: 2 tests passed (VOID and REVERSED status detection, reference tracking).
- **Total: 11 tests passed, 0 failures, 0 errors.**

### Running Python ETL Unit & Integration Tests (pytest)
```bash
pytest tests/ -v
```
**Results:**
- `test_clean_string`: String trimming and null handling.
- `test_calculate_age` & `test_calculate_tenure_months`: Demographic enrichment calculations.
- `test_client_validation_and_rejection`: Rejection of missing names, non-10-digit phones, and duplicate mobile numbers.
- `test_policy_referential_integrity_and_date_logic`: Rejection of orphan policies, inverted start/expiry dates, and negative premiums.
- `test_renewal_risk_expired_policy`: Expired policy correctly assigned `CRITICAL` risk.
- `test_renewal_risk_critical_upcoming_expiry`: Policy expiring in 4 days assigned urgent tier.
- `test_renewal_risk_low_risk_healthy_policy`: 100% compliant policy with distant expiry assigned `LOW` risk.
- `test_monthly_premium_aggregation_excludes_void`: Verifies that VOID and REVERSED payments are strictly excluded from net collections.
- `test_transformation_idempotency`: Verifies repeatable, deterministic outputs for idempotent database upsert.
- `test_full_pipeline_dry_run` & `test_full_pipeline_with_mock_load`: End-to-end extraction and load integration.
- **Total: 12 tests passed, 0 failures, 0 errors.**

---

## 🛡️ Enterprise Data Engineering & Security Features

| Feature | Implementation Detail |
|---|---|
| **Password Security** | PBKDF2WithHmacSHA256 with 65,536 iterations, 256-bit key length, and 16-byte random salt. Legacy plaintext hashes are transparently upgraded upon successful login. |
| **Session Control** | Jakarta `AuthFilter` guards all endpoints, validates active session, and sends `no-cache, no-store` HTTP headers to prevent browser back-button caching after logout. |
| **Soft Deletion** | Neither clients, policies, nor payments are ever physically deleted (`DELETE` queries are prohibited). Clients toggle `ACTIVE`/`INACTIVE`, policies transition to `CANCELLED`, and payments are marked `VOID` or `REVERSED`. |
| **Policy Renewal Lineage** | Atomic two-phase database transaction (`setAutoCommit(false)`): updates predecessor policy to `RENEWED` and inserts successor policy referencing `parent_policy_id`. |
| **Reporting Star Schema** | Clean separation of transactional OLTP (`insurance_db`) and analytical OLAP (`insurance_reporting_db`). Star schema contains `dim_client`, `dim_policy`, and `fact_payment`. |
| **Renewal Risk Modeling** | Multi-factor risk algorithm calculates policy lapse probability using expiry horizon, payment compliance ratio, and bounced transaction penalties. |
| **Idempotent Loading** | MySQL `ON DUPLICATE KEY UPDATE` ensures pipeline can be re-run indefinitely without generating duplicate reporting records. |
| **Automation Ready** | Includes Windows batch script (`run_pipeline.bat`) and task scheduler script (`schedule_pipeline.bat`) for unattended cron/scheduled execution. |

---

## 🎓 Academic Defense & MCA Project Highlights

When presenting this project in a viva or interview:
1. **Explain the Decoupled Architecture**: Explain why high-volume analytics should never run directly on the transactional database. OLTP requires fast index-backed inserts/updates; OLAP queries aggregate millions of rows and would lock transactional tables.
2. **Explain the Star Schema**: Discuss how `dim_client` and `dim_policy` surround `fact_payment`, allowing multi-dimensional rollups across time, geography, policy type, and client demographics.
3. **Walk Through the Renewal Transaction**: Show how `PolicyServlet` guarantees database consistency by locking the old record, updating it to `RENEWED`, and inserting the renewed record with `parent_policy_id` inside a single commit.
4. **Discuss the Data Quality Audit Table**: Explain that enterprise pipelines do not simply crash when encountering bad data—they quarantine/reject corrupted records, log detailed audit reasons in `data_quality_audit`, and proceed with valid records under `COMPLETED_WITH_ISSUES` status.

---

## 📄 License
This project is licensed under the Apache 2.0 License.
