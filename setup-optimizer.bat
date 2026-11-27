@echo off
setlocal DisableDelayedExpansion
set "OPTIMIZER_LAUNCHER=%~dp0optimize-now.bat"
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -Command "$ErrorActionPreference = 'Stop'; if (-not (Test-Path -LiteralPath $env:OPTIMIZER_LAUNCHER -PathType Leaf)) { throw 'The optimizer launcher is missing.' }; $desktop = [Environment]::GetFolderPath('DesktopDirectory'); if (-not $desktop) { throw 'Could not locate the desktop folder.' }; $shell = New-Object -ComObject WScript.Shell; $shortcut = $shell.CreateShortcut((Join-Path $desktop 'Windows 11 Optimizer.lnk')); $shortcut.TargetPath = $env:OPTIMIZER_LAUNCHER; $shortcut.WorkingDirectory = Split-Path -LiteralPath $env:OPTIMIZER_LAUNCHER; $shortcut.Description = 'Windows 11 Service Optimizer'; $shortcut.Save()"
set "result=%errorlevel%"
if "%result%"=="0" (
    echo Desktop shortcut created. Right-click it and choose Run as administrator.
) else (
    echo Could not create the desktop shortcut. Review the error above.
)
pause
exit /b %result%
