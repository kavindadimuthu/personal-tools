@echo off
REM =========================================
REM Port Killer Batch File
REM This script unblocks and executes the Kill-Ports.ps1 PowerShell script
REM =========================================

setlocal enabledelayedexpansion

REM Get the directory where this batch file is located
set "SCRIPT_DIR=%~dp0"
set "PS_SCRIPT=%SCRIPT_DIR%Kill-Ports.ps1"

REM Check if the PowerShell script exists
if not exist "!PS_SCRIPT!" (
    echo Error: Kill-Ports.ps1 not found in %SCRIPT_DIR%
    pause
    exit /b 1
)

echo.
echo Preparing to run Port Killer script...
echo.

REM Unblock the PowerShell script file
echo Unblocking PowerShell script file...
powershell -ExecutionPolicy Bypass -Command "Unblock-File -Path '!PS_SCRIPT!' -Confirm:$false" >nul 2>&1

if errorlevel 1 (
    echo Warning: Could not unblock file, attempting to continue anyway...
)

REM Execute the PowerShell script with all passed arguments
powershell -ExecutionPolicy Bypass -File "!PS_SCRIPT!" %*

if errorlevel 1 (
    echo.
    echo Error: Script execution failed with exit code %errorlevel%
    pause
    exit /b %errorlevel%
)

endlocal
exit /b 0