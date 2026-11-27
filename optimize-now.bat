@echo off
setlocal DisableDelayedExpansion
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -ExecutionPolicy Bypass -File "%~dp0disable-services.ps1"
set "result=%errorlevel%"
echo.
if not "%result%"=="0" echo The optimizer reported an error. Review the output above.
pause
exit /b %result%
