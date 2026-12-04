@echo off
REM ============================================================================
REM Insurance Renewal Data Pipeline - Windows Execution Script
REM ============================================================================
echo [INFO] Starting Insurance Renewal Data Pipeline...
cd /d "%~dp0"

REM Activate virtualenv if present
if exist "venv\Scripts\activate.bat" (
    call venv\Scripts\activate.bat
)

REM Verify Python is available
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python is not installed or not in system PATH.
    echo Please install Python 3.9+ and add it to PATH.
    pause
    exit /b 1
)

REM Run ETL Pipeline
python run_pipeline.py %*

if %errorlevel% equ 0 (
    echo [SUCCESS] Pipeline execution finished successfully.
) else (
    echo [ERROR] Pipeline execution encountered an issue. See logs above.
)

exit /b %errorlevel%
