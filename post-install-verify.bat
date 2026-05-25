@echo off
title AK Toolkit - Post-Install Verify

echo ================================================
echo   AK Safety Toolkit - Post-Install Verify
echo ================================================
echo.
echo This script verifies AK installation and toolkit readiness.
echo.
pause

set PASS=0
set FAIL=0
set WARN=0

echo.
echo [1] Checking main program directory...
if exist "C:\ProgramData\AKPlatform\AK.exe" (
    echo     [OK] AK.exe exists
    set /a PASS+=1
) else (
    echo     [X] AK.exe not found - Please install AK first
    set /a FAIL+=1
)

echo.
echo [2] Checking kernel driver files...
if exist "C:\WINDOWS\akdriversys.sys" (
    echo     [OK] akdriversys.sys exists
    set /a PASS+=1
) else (
    echo     [X] akdriversys.sys not found
    set /a FAIL+=1
)

if exist "C:\WINDOWS\system32\DRIVERS\Hgate.sys" (
    echo     [OK] Hgate.sys exists
    set /a PASS+=1
) else (
    echo     [X] Hgate.sys not found
    set /a FAIL+=1
)

echo.
echo [3] Checking driver registry services...
reg query "HKLM\SYSTEM\CurrentControlSet\Services\akdriversys" >nul 2>&1
if %errorlevel% equ 0 (
    echo     [OK] akdriversys service registered
    set /a PASS+=1
) else (
    echo     [X] akdriversys service not registered
    set /a FAIL+=1
)

reg query "HKLM\SYSTEM\CurrentControlSet\Services\Hgate" >nul 2>&1
if %errorlevel% equ 0 (
    echo     [OK] Hgate service registered
    set /a PASS+=1
) else (
    echo     [X] Hgate service not registered
    set /a FAIL+=1
)

echo.
echo [4] Checking network adapter binding component...
powershell -Command "Get-NetAdapterBinding -ComponentID ms_hgate -EA SilentlyContinue | Out-Null"
if %errorlevel% equ 0 (
    echo     [OK] ms_hgate component registered
    set /a PASS+=1
) else (
    echo     [!] ms_hgate not registered (may need to run AK once)
    set /a WARN+=1
)

echo.
echo [5] Checking CA certificate files...
if exist "C:\ProgramData\AKPlatform\ca.crt" (
    echo     [OK] ca.crt exists
    set /a PASS+=1
) else (
    echo     [!] ca.crt not found (may need to run AK once)
    set /a WARN+=1
)

echo.
echo [6] Checking current driver status...
sc.exe query akdriversys 2>nul | find "STOPPED" >nul
if %errorlevel% equ 0 (
    echo     [OK] akdriversys STOPPED
    set /a PASS+=1
) else (
    sc.exe query akdriversys 2>nul | find "RUNNING" >nul
    if %errorlevel% equ 0 (
        echo     [!] akdriversys RUNNING - Run AK.bat to disable
        set /a WARN+=1
    ) else (
        echo     [?] akdriversys status unknown
        set /a WARN+=1
    )
)

sc.exe query Hgate 2>nul | find "STOPPED" >nul
if %errorlevel% equ 0 (
    echo     [OK] Hgate STOPPED
    set /a PASS+=1
) else (
    sc.exe query Hgate 2>nul | find "RUNNING" >nul
    if %errorlevel% equ 0 (
        echo     [!] Hgate RUNNING - Run AK.bat to disable
        set /a WARN+=1
    ) else (
        echo     [?] Hgate status unknown
        set /a WARN+=1
    )
)

echo.
echo [7] Checking driver startup type...
for /f "tokens=3" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\akdriversys" /v Start 2^>nul ^| find "0x"') do set AKSTART=%%a
if "%AKSTART%"=="0x4" (
    echo     [OK] akdriversys startup: Disabled ^(SAFE^)
    set /a PASS+=1
) else if "%AKSTART%"=="0x3" (
    echo     [!] akdriversys startup: Demand ^(can be started manually^)
    set /a WARN+=1
) else if "%AKSTART%"=="0x2" (
    echo     [X] akdriversys startup: Auto ^(starts at boot^)
    set /a FAIL+=1
) else if "%AKSTART%"=="0x1" (
    echo     [X] akdriversys startup: System ^(loads at boot^)
    set /a FAIL+=1
) else (
    echo     [?] akdriversys startup: %AKSTART%
    set /a WARN+=1
)

for /f "tokens=3" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Services\Hgate" /v Start 2^>nul ^| find "0x"') do set HGSTART=%%a
if "%HGSTART%"=="0x4" (
    echo     [OK] Hgate startup: Disabled ^(SAFE^)
    set /a PASS+=1
) else if "%HGSTART%"=="0x3" (
    echo     [!] Hgate startup: Demand ^(can be started manually^)
    set /a WARN+=1
) else if "%HGSTART%"=="0x2" (
    echo     [X] Hgate startup: Auto ^(starts at boot^)
    set /a FAIL+=1
) else if "%HGSTART%"=="0x1" (
    echo     [X] Hgate startup: System ^(loads at boot^)
    set /a FAIL+=1
) else (
    echo     [?] Hgate startup: %HGSTART%
    set /a WARN+=1
)

echo.
echo ================================================
echo   Verify Result
echo ================================================
echo   Passed: %PASS%
echo   Warnings: %WARN%
echo   Failed: %FAIL%
echo ================================================
echo.

if %FAIL% equ 0 (
    if %WARN% equ 0 (
        echo [OK] AK installed correctly. Toolkit ready.
        echo     If drivers are running, run AK.bat to disable.
    ) else (
        echo [!] Warnings found. Toolkit should work.
        echo     Suggestion: Run AK.bat to ensure drivers are disabled.
    )
) else (
    echo [X] Failures found. Please check if AK is installed correctly.
)

echo.
pause
