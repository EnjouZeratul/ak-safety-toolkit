@echo off
title AK Installation Monitor

echo ================================================
echo   AK Installation Monitor
echo ================================================
echo.
echo This script monitors registry and file changes
echo during AK installation.
echo.
echo Usage:
echo   1. Run this script as Administrator
echo   2. Install AK while monitoring
echo   3. Press any key when installation completes
echo.
echo Duration: Manual stop (press any key to finish)
echo ================================================
echo.

pause

:: Create temp files for snapshots
set SNAPSHOT_DIR=D:\TA\AKSTARTDOWN\install-monitor-temp
if not exist "%SNAPSHOT_DIR%" mkdir "%SNAPSHOT_DIR%"
set BEFORE_REG=%SNAPSHOT_DIR%\reg_before.txt
set AFTER_REG=%SNAPSHOT_DIR%\reg_after.txt
set BEFORE_FILES=%SNAPSHOT_DIR%\files_before.txt
set AFTER_FILES=%SNAPSHOT_DIR%\files_after.txt
set BEFORE_DRIVERS=%SNAPSHOT_DIR%\drivers_before.txt
set AFTER_DRIVERS=%SNAPSHOT_DIR%\drivers_after.txt
set RESULT=%SNAPSHOT_DIR%\changes.txt

echo.
echo [Step 1] Taking BEFORE snapshot...
echo.

:: Registry - Services
echo Collecting services registry...
reg export "HKLM\SYSTEM\CurrentControlSet\Services" "%SNAPSHOT_DIR%\services_before.reg" /y >nul 2>&1
reg query "HKLM\SYSTEM\CurrentControlSet\Services" /s >"%BEFORE_REG%" 2>&1

:: Files - AK directories
echo Collecting AK directories...
dir /s /b "C:\ProgramData\AKPlatform" >"%BEFORE_FILES%" 2>&1
dir /s /b "C:\Program Files\AKPlatform" >>"%BEFORE_FILES%" 2>&1
dir /s /b "C:\Program Files (x86)\AKPlatform" >>"%BEFORE_FILES%" 2>&1

:: Drivers
echo Collecting driver files...
dir /b "C:\WINDOWS\*.sys" >"%BEFORE_DRIVERS%" 2>&1
dir /b "C:\WINDOWS\system32\DRIVERS\*.sys" >>"%BEFORE_DRIVERS%" 2>&1

echo.
echo [Step 1 Complete] BEFORE snapshot saved.
echo.
echo ================================================
echo   NOW: Install AK accelerator
echo   Press any key here when installation completes
echo ================================================
echo.
pause >nul

echo.
echo [Step 2] Taking AFTER snapshot...
echo.

:: Registry - Services
echo Collecting services registry...
reg export "HKLM\SYSTEM\CurrentControlSet\Services" "%SNAPSHOT_DIR%\services_after.reg" /y >nul 2>&1
reg query "HKLM\SYSTEM\CurrentControlSet\Services" /s >"%AFTER_REG%" 2>&1

:: Files - AK directories
echo Collecting AK directories...
dir /s /b "C:\ProgramData\AKPlatform" >"%AFTER_FILES%" 2>&1
dir /s /b "C:\Program Files\AKPlatform" >>"%AFTER_FILES%" 2>&1
dir /s /b "C:\Program Files (x86)\AKPlatform" >>"%AFTER_FILES%" 2>&1

:: Drivers
echo Collecting driver files...
dir /b "C:\WINDOWS\*.sys" >"%AFTER_DRIVERS%" 2>&1
dir /b "C:\WINDOWS\system32\DRIVERS\*.sys" >>"%AFTER_DRIVERS%" 2>&1

echo.
echo [Step 2 Complete] AFTER snapshot saved.
echo.

:: Compare
echo [Step 3] Comparing snapshots...
echo.

:: Create result file
echo AK Installation Monitor Report >"%RESULT%"
echo Generated: %date% %time% >>"%RESULT%"
echo ================================================ >>"%RESULT%"
echo. >>"%RESULT%"

:: Compare drivers
echo [NEW DRIVERS] >>"%RESULT%"
for /f "tokens=*" %%a in ('type "%AFTER_DRIVERS%" 2^>nul') do (
    findstr /x /c:"%%a" "%BEFORE_DRIVERS%" >nul 2>&1
    if errorlevel 1 (
        echo   %%a >>"%RESULT%"
        echo   [DRV+] %%a
    )
)
echo. >>"%RESULT%"

:: Compare AK files
echo [NEW FILES] >>"%RESULT%"
for /f "tokens=*" %%a in ('type "%AFTER_FILES%" 2^>nul') do (
    findstr /x /c:"%%a" "%BEFORE_FILES%" >nul 2>&1
    if errorlevel 1 (
        echo   %%a >>"%RESULT%"
        echo   [FILE+] %%a
    )
)
echo. >>"%RESULT%"

:: Check specific AK registry keys
echo [NEW REGISTRY KEYS] >>"%RESULT%"
reg query "HKLM\SYSTEM\CurrentControlSet\Services\akdriversys" >nul 2>&1
if errorlevel 1 (
    echo   akdriversys - NOT FOUND (before) >>"%RESULT%"
) else (
    echo   [REG+] akdriversys service registered
    echo   [REG+] akdriversys service registered >>"%RESULT%"
)

reg query "HKLM\SYSTEM\CurrentControlSet\Services\Hgate" >nul 2>&1
if errorlevel 1 (
    echo   Hgate - NOT FOUND (before) >>"%RESULT%"
) else (
    echo   [REG+] Hgate service registered
    echo   [REG+] Hgate service registered >>"%RESULT%"
)

reg query "HKLM\SOFTWARE\AKPlatform" >nul 2>&1
if errorlevel 1 (
    echo   AKPlatform - NOT FOUND (before) >>"%RESULT%"
) else (
    echo   [REG+] HKLM\SOFTWARE\AKPlatform
    echo   [REG+] HKLM\SOFTWARE\AKPlatform >>"%RESULT%"
)

echo. >>"%RESULT%"
echo ================================================ >>"%RESULT%"

:: Copy result to toolkit folder
copy "%RESULT%" "D:\TA\AKSTARTDOWN\install-watch-log.txt" >nul 2>&1

echo.
echo ================================================
echo   Monitor Complete
echo ================================================
echo.
echo Results saved to:
echo   D:\TA\AKSTARTDOWN\install-watch-log.txt
echo.
echo Full snapshots saved to:
echo   %SNAPSHOT_DIR%
echo.

pause
