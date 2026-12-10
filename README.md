# Insurance Renewal & Analytics Data Pipeline

A web-based insurance management application with a Python ETL pipeline
that transforms operational client, policy, and payment data into
reporting datasets.

The project combines **Java Servlets, JSP, JDBC, MySQL, Python, Pandas,
and SQLAlchemy**. The Java application manages operational records; the
Python pipeline extracts, validates, transforms, and loads data into a
separate reporting database.

## Project overview

The system has three main parts:

1.  **Operational web application** --- administrator login, client,
    policy and payment workflows, and an operational dashboard.
2.  **Python ETL pipeline** --- extracts data from the operational
    database, performs data-quality checks and analytical
    transformations, and loads reporting tables.
3.  **Reporting interface** --- Java servlets read the reporting
    database and display monthly collections, policy expiry information,
    missed-payment indicators, renewal-risk analysis, data-quality audit
    records, and pipeline execution details.

## Implemented features

### Java web application

-   **Administrator authentication**
    -   Login and logout.
    -   Password hashing with `PBKDF2WithHmacSHA256`, a random 16-byte
        salt, 65,536 iterations, and a 256-bit derived key.
    -   Legacy plaintext password verification with an upgrade to the
        hashed format after a successful login.
    -   Session validation through `AuthFilter`; the application session
        timeout is 30 minutes.
-   **Client management**
    -   Add, view, update, search, and filter client records.
    -   Toggle client status between `ACTIVE` and `INACTIVE` rather than
        deleting the client record.
-   **Policy management**
    -   Add, view, update, search, and filter policies.
    -   Cancel policies.
    -   Renew a policy through a database transaction that updates the
        predecessor policy and inserts a successor linked through
        `parent_policy_id`.
-   **Payment management**
    -   Record, view, search, and filter payments.
    -   Update payment details.
    -   Mark payments as `VOID` or `REVERSED` without deleting the
        payment row.
    -   Prevent further status changes when a payment is already `VOID`
        or `REVERSED`.
    -   Check transaction-reference uniqueness in the application and
        enforce it with a database unique constraint.
-   **Operational dashboard**
    -   Client and policy totals and status counts.
    -   Expiring-policy indicators.
    -   Payment totals, completed collection amount, and void/reversed
        payment count.
-   **Search**
    -   Policy search by policy number, policy type, and status.

### Python ETL pipeline

The pipeline is started through `run_pipeline.py` and is organized into
extraction, transformation, and loading modules.


#### Extract

- Reads client, policy, and payment records from `insurance_db`.
- Uses Pandas DataFrames to pass extracted data to the transformation stage.

#### Transform and validate

- Trims and normalizes selected string fields.
- Client checks include missing names, 10-digit mobile-number format, duplicate mobile numbers, and missing, unparseable, or future dates of birth.
- Non-standard email formats are recorded as warnings; they are not rejected by the current transformation logic.
- Policy checks include missing or duplicate policy numbers, references to clients that were not accepted, non-positive premiums, and invalid start/expiry date order.
- Payment checks include references to policies or clients that were not accepted, non-positive amounts, and missing or unparseable payment dates.
- Separates accepted and rejected records in the transformation result and records validation outcomes and reasons in `data_quality_audit`.
- Enriches client data with calculated age and tenure in months.
- Enriches policy data with renewal lineage, days-to-expiry, and expiry flags.

#### Renewal-risk analysis

- Calculates a rule-based score from 0 to 100 using expiry proximity, payment-compliance indicators, and failed/void/reversed transaction history.
- Assigns `LOW`, `MEDIUM`, `HIGH`, or `CRITICAL` risk levels.
- Stores risk factors and a recommended follow-up action for each assessed policy.
- This is a deterministic heuristic, not a trained machine-learning model or a calibrated churn-probability forecast.

#### Monthly payment summary

- Aggregates payment records by payment year and month.
- Calculates completed collection amount and completed payment count.
- Tracks void/reversed payment count and amount separately.

#### Load

- Loads transformed records into `insurance_reporting_db`.
- Uses MySQL `INSERT ... ON DUPLICATE KEY UPDATE` statements for repeatable dimension, fact, and analytical-table loads.
- Uses a database transaction for the reporting load.
- Records pipeline execution metrics and status in `etl_pipeline_log`.

### Reporting interface

The reporting servlets query the reporting database for:

-   Monthly premium collections.
-   Expiring and expired policies.
-   Missed-payment indicators and renewal-risk records.
-   Data-quality audit history.
-   Latest ETL execution details.

The renewal analytics page displays expiry horizons, risk-level counts,
average risk score, risk factors, and recommended actions. If the
reporting database is unavailable, the servlet displays a status message
and uses limited operational expiry estimates.

## Architecture

``` text
                 JAVA WEB APPLICATION
             Jakarta Servlets / JSP / JDBC
                         |
           +-------------+--------------+
           |             |              |
       Clients         Policies       Payments
           |             |              |
           +-------------+--------------+
                         |
                         v
                 OPERATIONAL DATABASE
                    insurance_db
               admin / Client / Policy
                       Payment
                         |
                         | Extract
                         v
                  PYTHON ETL PIPELINE
                  Pandas / SQLAlchemy
                         |
              +----------+----------+
              |          |          |
           Extract    Transform     Load
                         |
             Validation / Enrichment
             Renewal-risk scoring
             Monthly aggregation
             Data-quality audit
                         |
                         v
                 REPORTING DATABASE
                insurance_reporting_db
                         |
          +--------------+----------------+
          |              |                |
      Dimensions     Payment fact     Analytics and
      dim_client     fact_payment     audit tables
      dim_policy                      risk / monthly /
                                      quality / ETL log
          |              |                |
          +--------------+----------------+
                         |
                         v
                JAVA REPORTING SERVLETS
                   Reports / Analytics
```

## Database design

### Operational database: `insurance_db`

| Table | Purpose |
|---|---|
| `admin` | Administrator login records |
| `Client` | Client details and `ACTIVE` / `INACTIVE` status |
| `Policy` | Policy details, status, premium information, and renewal parent reference |
| `Payment` | Payment records, status, remarks, and transaction reference |

The operational schema includes primary keys, foreign keys, unique constraints, check constraints, and indexes. Payment transaction references are protected by `uq_payment_transaction_ref`.

### Reporting database: `insurance_reporting_db`

| Table | Purpose |
|---|---|
| `dim_client` | Client dimension with age and tenure enrichment |
| `dim_policy` | Policy dimension with renewal lineage and expiry attributes |
| `fact_payment` | Payment fact records linked to client and policy surrogate keys |
| `renewal_risk_analysis` | Policy-level risk scores, factors, and recommended actions |
| `monthly_premium_summary` | Monthly payment collection aggregates |
| `data_quality_audit` | Accepted, rejected, and warning audit records |
| `etl_pipeline_log` | ETL execution status and processing metrics |

## Technology stack

| Area | Technologies |
|---|---|
| Backend | Java, Jakarta Servlet API 6.0, JSP, JDBC |
| Web container | Apache Tomcat 10.1+ |
| Build | Apache Maven |
| Operational and reporting databases | MySQL 8.0+ |
| Database connectivity | MySQL Connector/J, PyMySQL, SQLAlchemy |
| ETL and transformation | Python, Pandas, NumPy |
| Configuration | Environment variables, `python-dotenv` |
| Testing | JUnit 5, pytest |

The Maven project compiles Java source and target level 11. A JDK 11 or later is required.

## Repository structure

``` text
InsuranceRenewalPipeline/
├── pom.xml
├── requirements.txt
├── .env.example
├── run_pipeline.py
├── run_pipeline.bat
├── schedule_pipeline.bat
├── etl/
│   ├── config.py
│   ├── extract.py
│   ├── transform.py
│   ├── load.py
│   └── pipeline.py
├── sql/
│   ├── 01_operational_schema.sql
│   ├── 02_operational_seed_data.sql
│   ├── 03_reporting_schema.sql
│   └── 04_sample_analytics_queries.sql
├── src/
│   ├── main/
│   │   ├── java/com/mycompany/insurancerenewalpipeline/
│   │   │   ├── AuthFilter.java
│   │   │   ├── LoginServlet.java
│   │   │   ├── LogoutServlet.java
│   │   │   ├── PasswordUtil.java
│   │   │   ├── DBConnection.java
│   │   │   ├── Client.java
│   │   │   ├── ClientServlet.java
│   │   │   ├── Policy.java
│   │   │   ├── PolicyServlet.java
│   │   │   ├── Payment.java
│   │   │   ├── PaymentServlet.java
│   │   │   ├── DashboardServlet.java
│   │   │   ├── SearchServlet.java
│   │   │   ├── ReportsServlet.java
│   │   │   └── RenewalAnalyticsServlet.java
│   │   └── webapp/
│   │       ├── login.html
│   │       ├── Dashboard.jsp
│   │       ├── Client.jsp
│   │       ├── Policy.jsp
│   │       ├── Payment.jsp
│   │       ├── Search.jsp
│   │       ├── Reports.jsp
│   │       ├── RenewalAnalytics.jsp
│   │       └── WEB-INF/
│   └── test/
│       └── java/com/mycompany/insurancerenewalpipeline/
├── tests/
│   ├── test_transform.py
│   ├── test_renewal_risk.py
│   ├── test_monthly_summary.py
│   ├── test_idempotency.py
│   └── test_pipeline_integration.py
└── docs/
    ├── ARCHITECTURE.md
    ├── PIPELINE_WORKFLOW.md
    └── MCA_INTERVIEW_GUIDE.md
```

## Setup and execution

### 1. Prerequisites

-   JDK 11 or later
-   Apache Maven 3.8+
-   Apache Tomcat 10.1+
-   MySQL 8.0+
-   Python 3.9+
-   Git

### 2. Clone the repository

``` bash
git clone https://github.com/shivam2003lakhera-eng/InsuranceRenewalPipeline.git
cd InsuranceRenewalPipeline
```

### 3. Create the databases and tables

Run the SQL files from the project root:

``` bash
mysql -u root -p < sql/01_operational_schema.sql
mysql -u root -p < sql/02_operational_seed_data.sql
mysql -u root -p < sql/03_reporting_schema.sql
```

The seed script inserts sample administrator, client, policy, and
payment records. Use credentials configured for your local administrator
account; do not publish database passwords or sample credentials.

### 4. Configure the Python ETL environment

Create a virtual environment and install the dependencies:

``` bash
python -m venv .venv
```

Windows:

``` cmd
.venv\Scripts\activate
copy .env.example .env
```

Linux/macOS:

``` bash
source .venv/bin/activate
cp .env.example .env
```

Edit `.env` with the credentials for both databases:

``` env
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

ETL_LOG_LEVEL=INFO
ETL_BATCH_SIZE=1000
```

Install the Python dependencies:

```bash
pip install -r requirements.txt
```
### 5. Configure database credentials for the Java application

The Java `DBConnection` class does **not** load `.env`. It reads
database settings from operating-system environment variables or Java
system properties. Configure the variables in the environment inherited
by the Tomcat process:

``` text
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

On Windows, if starting Tomcat from Command Prompt, set the variables in
that same Command Prompt session before starting Tomcat. If starting
Tomcat through an IDE or Windows service, configure the variables for
that process instead. Java system properties with the same names are
also supported.

### 6. Run the Python ETL pipeline

Install the dependencies and configure `.env` first.

Run the complete pipeline:

``` bash
python run_pipeline.py
```

Windows batch wrapper:

``` cmd
run_pipeline.bat
```

Dry run --- extract and transform without loading the reporting
database:

``` bash
python run_pipeline.py --dry-run
```

Enable debug logging:

``` bash
python run_pipeline.py --log-level DEBUG
```

Run calculations using a specified reference date:

``` bash
python run_pipeline.py --as-of-date 2026-11-15
```

The pipeline prints an execution summary containing status, extracted
counts, accepted and rejected record counts, loaded record count,
risk-profile count, and monthly aggregation count.

### 7. Build and deploy the Java application

From the project root:

``` bash
mvn clean package
```

The WAR file is generated at:

``` text
target/InsuranceRenewalPipeline-1.0-SNAPSHOT.war
```

Copy the WAR file into the `webapps` directory of your Tomcat
installation and start or restart Tomcat.

Open:

``` text
http://localhost:8080/InsuranceRenewalPipeline-1.0-SNAPSHOT/
```

The Java application needs the database environment variables described
above. The Python `.env` file alone is not sufficient for the Java
process.

## Testing

### Python tests

Run:

``` bash
pytest tests/ -v
```

The repository contains 12 Python tests covering:

-   String cleanup, age, and tenure calculations.
-   Client validation and rejected records.
-   Policy relationship and date validation.
-   Renewal-risk scoring scenarios.
-   Monthly collection aggregation and void/reversed exclusion.
-   Transformation repeatability.
-   Pipeline dry-run and mocked-load integration paths.

### Java tests

Run:

``` bash
mvn test
```

The repository contains 11 JUnit 5 test methods across:

-   `PasswordUtilTest`
-   `ClientModelTest`
-   `PolicyRenewalModelTest`
-   `PaymentModelTest`

These tests cover password hashing and verification, client status
behavior, policy renewal model behavior, and payment status/reference
behavior. They are unit tests; they do not constitute end-to-end testing
of the deployed web application.

## Scheduling the ETL pipeline on Windows

The repository includes `schedule_pipeline.bat`. Running it registers a
Windows Task Scheduler task named `InsuranceRenewalETLPipeline`,
configured to run daily at 02:00.

The task is not registered automatically. Run the script deliberately
after configuring the environment and confirming that the pipeline works
manually. The scheduled task must run under a Windows account that can
access Python, the project directory, and the configured database
credentials.

## Current implementation boundaries

- Renewal-risk scores are rule-based indicators. They are not predictions from a trained machine-learning model.
- Payment-compliance scoring uses the payment information and expected payment counts available in the current implementation; it is not driven by a full installment schedule with individual due dates.
- The `is_expiring_30_days` field currently uses a 90-day lookahead in the ETL transformation.
- The 31–60-day expiry scoring branch is currently unreachable because of the order of conditions in the risk-scoring logic.
- Active-policy counts reflect the data available when the ETL pipeline runs; they are not historical month-end snapshots.

## Documentation

Additional project documentation is available in `docs/`:

-   `ARCHITECTURE.md` --- architecture and design notes.
-   `PIPELINE_WORKFLOW.md` --- ETL workflow and transformation details.
