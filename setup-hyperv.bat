@echo off
echo ============================================
echo  Claude Cowork Hyper-V Setup (Admin Required)
echo ============================================
echo.

REM Check admin
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Please run this script as Administrator
    pause
    exit /b 1
)

echo [1/3] Installing Hyper-V packages...
for /f %%i in ('dir /b %SystemRoot%\servicing\Packages\*Hyper-V*.mum 2^>nul') do (
    dism /online /norestart /add-package:"%SystemRoot%\servicing\Packages\%%i" >nul 2>&1
)
echo   Done.

echo [2/3] Enabling Hyper-V feature...
DISM /Online /Enable-Feature /FeatureName:Microsoft-Hyper-V /All /LimitAccess >nul 2>&1
echo   Done.

echo [3/3] Adding %USERNAME% to Hyper-V Administrators...
net localgroup "Hyper-V Administrators" %USERNAME% /add >nul 2>&1
echo   Done.

echo.
echo ============================================
echo  Setup complete! Please RESTART your computer.
echo ============================================
echo.
echo After restart, run: powershell -File setup-monitor.ps1
pause
