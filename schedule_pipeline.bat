@echo off
REM ============================================================================
REM Insurance Renewal Data Pipeline - Windows Task Scheduler Setup
REM Configures a daily scheduled task to run the ETL pipeline at 02:00 AM
REM ============================================================================

echo ===========================================================================
echo Setting up Daily Windows Task for Insurance Renewal Pipeline
echo ===========================================================================

set TASK_NAME=InsuranceRenewalETLPipeline
set SCRIPT_PATH=%~dp0run_pipeline.bat

echo Task Name:   %TASK_NAME%
echo Script Path: %SCRIPT_PATH%
echo Schedule:    Daily at 02:00 AM
echo.

schtasks /create /tn "%TASK_NAME%" /tr "\"%SCRIPT_PATH%\"" /sc daily /st 02:00 /f

if %errorlevel% equ 0 (
    echo [SUCCESS] Scheduled task "%TASK_NAME%" registered successfully.
    echo To view registered task: schtasks /query /tn "%TASK_NAME%"
    echo To run task immediately: schtasks /run /tn "%TASK_NAME%"
    echo To delete task:          schtasks /delete /tn "%TASK_NAME%" /f
) else (
    echo [ERROR] Failed to register task. Please run Command Prompt as Administrator.
)

pause
