@echo off
title AK Driver Force Disable (Safe Mode)

echo ================================================
echo   AK Driver Force Disable - Safe Mode
echo ================================================
echo.
echo This script will:
echo   1. Set AK driver startup type to Disabled (Start=4)
echo   2. Remove network adapter bindings
echo   3. Requires reboot to take effect
echo.
echo If normal mode fails, run this in Safe Mode.
echo.
echo ================================================
echo.

pause

echo.
echo [Step 1] Set driver startup type to Disabled (4)...
reg add "HKLM\SYSTEM\CurrentControlSet\Services\akdriversys" /v Start /t REG_DWORD /d 4 /f
reg add "HKLM\SYSTEM\CurrentControlSet\Services\Hgate" /v Start /t REG_DWORD /d 4 /f

echo.
echo [Step 2] Verify changes...
reg query "HKLM\SYSTEM\CurrentControlSet\Services\akdriversys" /v Start
reg query "HKLM\SYSTEM\CurrentControlSet\Services\Hgate" /v Start

echo.
echo [Step 3] Attempt to remove network bindings (requires reboot)...
reg delete "HKLM\SYSTEM\CurrentControlSet\Control\Network\{4D36E972-E325-11CE-BFC1-08002BE10318}" /f 2>nul
echo (Above command may fail, this is normal)

echo.
echo [Step 4] Create boot cleanup script...
echo @echo off > "%TEMP%\ak-cleanup.bat"
echo reg add "HKLM\SYSTEM\CurrentControlSet\Services\akdriversys" /v Start /t REG_DWORD /d 4 /f >> "%TEMP%\ak-cleanup.bat"
echo reg add "HKLM\SYSTEM\CurrentControlSet\Services\Hgate" /v Start /t REG_DWORD /d 4 /f >> "%TEMP%\ak-cleanup.bat"
echo del "%%~f0" >> "%TEMP%\ak-cleanup.bat"

echo.
echo ================================================
echo   Done!
echo ================================================
echo.
echo Next steps:
echo   - Reboot for changes to take effect
echo   - If drivers still run after reboot:
echo     1. Hold Shift + click Restart
echo     2. Troubleshoot ^> Advanced ^> Startup Settings ^> Restart
echo     3. Press 4 for Safe Mode
echo     4. Run this script in Safe Mode
echo.
pause
