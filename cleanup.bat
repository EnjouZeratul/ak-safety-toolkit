@echo off
title AK Ad Cache Cleanup

:: --- Ad Image Cache ---
if exist "C:\ProgramData\AKPlatform\cache\bannerpic" (
    rd /s /q "C:\ProgramData\AKPlatform\cache\bannerpic"
    echo [DEL] cache\bannerpic
)
if exist "C:\ProgramData\AKPlatform\cache\actpic" (
    rd /s /q "C:\ProgramData\AKPlatform\cache\actpic"
    echo [DEL] cache\actpic
)
if exist "C:\ProgramData\AKPlatform\cache\boxpic" (
    rd /s /q "C:\ProgramData\AKPlatform\cache\boxpic"
    echo [DEL] cache\boxpic
)
if exist "C:\ProgramData\AKPlatform\cache\platpic" (
    rd /s /q "C:\ProgramData\AKPlatform\cache\platpic"
    echo [DEL] cache\platpic
)
if exist "C:\ProgramData\AKPlatform\cache\boxscript" (
    rd /s /q "C:\ProgramData\AKPlatform\cache\boxscript"
    echo [DEL] cache\boxscript
)

:: --- Chromium Ad Cache ---
if exist "C:\ProgramData\AKPlatform\mbcef73\cef_cache" (
    rd /s /q "C:\ProgramData\AKPlatform\mbcef73\cef_cache"
    echo [DEL] mbcef73\cef_cache
)

:: --- Log Files (contain user data: IP, account, game history) ---
if exist "C:\ProgramData\AKPlatform\log" (
    del /q "C:\ProgramData\AKPlatform\log\*.log" 2>nul
    echo [DEL] log\*.log
)

:: --- Temp Files ---
if exist "C:\ProgramData\AKPlatform\temp" (
    rd /s /q "C:\ProgramData\AKPlatform\temp"
    echo [DEL] temp
)

:: --- Speed Test Data ---
if exist "C:\ProgramData\AKPlatform\speed" (
    del /q "C:\ProgramData\AKPlatform\speed\*.*" 2>nul
    echo [DEL] speed\*
)

:: --- Crash Reports (contain user data sent to server) ---
if exist "C:\ProgramData\AKPlatform\CrashSender1403.exe" (
    echo [INFO] CrashSender exists - data may have been sent to dump.akspeedy.com
)

echo.
echo Cleanup done.
pause
