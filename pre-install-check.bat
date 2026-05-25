@echo off
title AK Toolkit - Pre-Install Check

echo ================================================
echo   AK Safety Toolkit - Pre-Install Check
echo ================================================
echo.

set PASS=0
set FAIL=0

:: Check 1: Admin rights
echo [1] Checking admin rights...
net session >nul 2>&1
if %errorlevel% equ 0 (
    echo     [OK] Admin rights granted
    set /a PASS+=1
) else (
    echo     [X] No admin rights - Run as Administrator
    set /a FAIL+=1
)

:: Check 2: PowerShell
echo [2] Checking PowerShell...
powershell -Command "Write-Output 'OK'" >nul 2>&1
if %errorlevel% equ 0 (
    echo     [OK] PowerShell available
    set /a PASS+=1
) else (
    echo     [X] PowerShell not available
    set /a FAIL+=1
)

:: Check 3: sc.exe
echo [3] Checking sc.exe (service control)...
sc.exe query >nul 2>&1
if %errorlevel% equ 0 (
    echo     [OK] sc.exe available
    set /a PASS+=1
) else (
    echo     [X] sc.exe not available
    set /a FAIL+=1
)

:: Check 4: reg.exe
echo [4] Checking reg.exe (registry)...
reg query HKLM >nul 2>&1
if %errorlevel% equ 0 (
    echo     [OK] reg.exe available
    set /a PASS+=1
) else (
    echo     [X] reg.exe not available
    set /a FAIL+=1
)

:: Check 5: taskkill
echo [5] Checking taskkill...
taskkill /? >nul 2>&1
if %errorlevel% equ 0 (
    echo     [OK] taskkill available
    set /a PASS+=1
) else (
    echo     [X] taskkill not available
    set /a FAIL+=1
)

:: Check 6: Network adapters
echo [6] Checking network adapters...
powershell -Command "Get-NetAdapter -EA SilentlyContinue | Select-Object -First 1 | Out-Null" >nul 2>&1
if %errorlevel% equ 0 (
    echo     [OK] Network adapters detected
    set /a PASS+=1
) else (
    echo     [!] No network adapters (may not affect usage)
    set /a PASS+=1
)

echo.
echo ================================================
echo   Result: %PASS% passed, %FAIL% failed
echo ================================================
echo.

if %FAIL% equ 0 (
    echo [OK] System meets requirements. Safe to install AK.
) else (
    echo [X] Please resolve the issues above before using this toolkit.
)

echo.
pause
