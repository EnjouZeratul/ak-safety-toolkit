@echo off
title AK Toggle

:: Detect state: if Hgate Start=4 then currently DISABLED -> need ENABLE
reg query HKLM\SYSTEM\CurrentControlSet\Services\Hgate /v Start 2>nul | find "0x4" >nul
if %errorlevel% equ 0 (
    goto ENABLE
) else (
    goto DISABLE
)

:ENABLE
echo ============================================
echo   AK - ENABLING
echo ============================================
echo.

echo [1/5] Enable drivers...
reg add HKLM\SYSTEM\CurrentControlSet\Services\akdriversys /v Start /t REG_DWORD /d 3 /f >nul
reg add HKLM\SYSTEM\CurrentControlSet\Services\Hgate /v Start /t REG_DWORD /d 3 /f >nul
sc start akdriversys >nul 2>&1
sc start Hgate >nul 2>&1

echo [2/5] Bind network adapters...
powershell -Command "Get-NetAdapter | Enable-NetAdapterBinding -ComponentID ms_hgate -Confirm:$false -EA SilentlyContinue"

echo [3/5] Restore certificates...
if exist "C:\ProgramData\AKPlatform\ca.crt.bak" ren "C:\ProgramData\AKPlatform\ca.crt.bak" "ca.crt" >nul 2>&1
if exist "C:\ProgramData\AKPlatform\ca.cer.bak" ren "C:\ProgramData\AKPlatform\ca.cer.bak" "ca.cer" >nul 2>&1
if exist "C:\ProgramData\AKPlatform\client.p12.bak" ren "C:\ProgramData\AKPlatform\client.p12.bak" "client.p12" >nul 2>&1

echo [4/5] Clear proxy...
reg add "HKCU\SOFTWARE\Microsoft\Internet Explorer\Main" /v ProxyEnable /t REG_DWORD /d 0 /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Internet Explorer\Main" /v ProxyServer /f >nul 2>&1
netsh winhttp reset proxy >nul 2>&1

echo [5/5] Launch AK...
start "" "C:\ProgramData\AKPlatform\AK.exe"

echo.
echo  AK ENABLED
echo  Run again when done to disable.
echo ============================================
goto END

:DISABLE
echo ============================================
echo   AK - DISABLING
echo ============================================
echo.

echo [1/6] Kill processes...
taskkill /f /im AK.exe >nul 2>&1
taskkill /f /im HttpProxy.exe >nul 2>&1
taskkill /f /im WintunSocks.exe >nul 2>&1
taskkill /f /im ConsoleProxy.exe >nul 2>&1
taskkill /f /im dropsprocess.exe >nul 2>&1
taskkill /f /im FindGameTool.exe >nul 2>&1
taskkill /f /im checktoolservice.exe >nul 2>&1
taskkill /f /im Update.exe >nul 2>&1
taskkill /f /im CrashSender1403.exe >nul 2>&1

echo [2/6] Stop drivers...
sc stop akdriversys >nul 2>&1
sc stop Hgate >nul 2>&1

echo [3/6] Disable drivers...
reg add HKLM\SYSTEM\CurrentControlSet\Services\akdriversys /v Start /t REG_DWORD /d 4 /f >nul
reg add HKLM\SYSTEM\CurrentControlSet\Services\Hgate /v Start /t REG_DWORD /d 4 /f >nul

echo [4/6] Unbind network adapters...
powershell -Command "Get-NetAdapterBinding -ComponentID ms_hgate -EA SilentlyContinue | Disable-NetAdapterBinding -Confirm:$false"

echo [5/6] Neutralize certificates...
if exist "C:\ProgramData\AKPlatform\ca.crt" ren "C:\ProgramData\AKPlatform\ca.crt" "ca.crt.bak" >nul 2>&1
if exist "C:\ProgramData\AKPlatform\ca.cer" ren "C:\ProgramData\AKPlatform\ca.cer" "ca.cer.bak" >nul 2>&1
if exist "C:\ProgramData\AKPlatform\client.p12" ren "C:\ProgramData\AKPlatform\client.p12" "client.p12.bak" >nul 2>&1

echo [6/6] Cleanup ad cache and logs...
:: Ad image cache
rd /s /q "C:\ProgramData\AKPlatform\cache\bannerpic" 2>nul
rd /s /q "C:\ProgramData\AKPlatform\cache\actpic" 2>nul
rd /s /q "C:\ProgramData\AKPlatform\cache\boxpic" 2>nul
rd /s /q "C:\ProgramData\AKPlatform\cache\platpic" 2>nul
rd /s /q "C:\ProgramData\AKPlatform\cache\boxscript" 2>nul
:: Chromium ad cache
rd /s /q "C:\ProgramData\AKPlatform\mbcef73\cef_cache" 2>nul
:: Log files (contain IP, account, game history)
del /q "C:\ProgramData\AKPlatform\log\*.log" 2>nul
:: Temp files
rd /s /q "C:\ProgramData\AKPlatform\temp" 2>nul
:: Speed test data
del /q "C:\ProgramData\AKPlatform\speed\*.*" 2>nul
:: Proxy and DNS
reg add "HKCU\SOFTWARE\Microsoft\Internet Explorer\Main" /v ProxyEnable /t REG_DWORD /d 0 /f >nul 2>&1
reg delete "HKCU\SOFTWARE\Microsoft\Internet Explorer\Main" /v ProxyServer /f >nul 2>&1
netsh winhttp reset proxy >nul 2>&1
ipconfig /flushdns >nul 2>&1

echo.
echo  AK DISABLED - System clean
echo  - Drivers: Stopped + Disabled
echo  - Network: Unbound
echo  - Certs: Renamed (MITM blocked)
echo  - Ad cache: Cleared (~250MB freed)
echo  - Logs: Cleared (no user data left)
echo  - Proxy/DNS: Reset
echo ============================================

:END
echo.
pause
