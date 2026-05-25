@echo off
title AK Driver Status Check

echo ================================================
echo   AK Driver Status Check
echo ================================================
echo.

echo [Driver Service Status]
sc query akdriversys 2>nul | findstr "STATE"
sc query Hgate 2>nul | findstr "STATE"
echo.

echo [Driver Startup Type]
echo Start value: 0=Boot, 1=System, 2=Auto, 3=Demand, 4=Disabled
reg query "HKLM\SYSTEM\CurrentControlSet\Services\akdriversys" /v Start 2>nul
reg query "HKLM\SYSTEM\CurrentControlSet\Services\Hgate" /v Start 2>nul
echo.

echo [Network Adapter Binding Status]
powershell -Command "Get-NetAdapterBinding -ComponentID ms_hgate -ErrorAction SilentlyContinue | Format-Table Name, Enabled -AutoSize"
echo.

echo [CA Certificate Status]
if exist "C:\ProgramData\AKPlatform\ca.crt" (
    echo CA cert: EXISTS
) else (
    echo CA cert: NOT FOUND
)
if exist "C:\ProgramData\AKPlatform\ca.crt.bak" (
    echo CA cert backup: EXISTS
)
echo.

echo [AK Process Status]
tasklist /fi "imagename eq AK.exe" 2>nul | find "AK.exe" >nul
if %errorlevel% equ 0 (
    echo AK.exe: RUNNING
) else (
    echo AK.exe: NOT RUNNING
)
echo.

pause