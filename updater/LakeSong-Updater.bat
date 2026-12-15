@echo off
rem LakeSong Updater. Keep LakeSong-Updater.bat, LakeSong-Updater.ps1,
rem and LakeSong-Updater.vbs in the same folder as LakeSong.exe.
rem Preferred launcher is LakeSong-Updater.vbs: it shows only the
rem small LakeSong Updater window, with no cmd window at all.
rem This .bat is retained for compatibility; a brief cmd flash is
rem inherent to .bat files. On Windows build 22000+ it starts
rem PowerShell through conhost --headless so no PowerShell console
rem flashes; older Windows uses hidden-window PowerShell and the
rem script hides its own console immediately. No pause in GUI mode.
rem Do not use start /min: minimized show-state can be inherited by
rem the first WinForms window. -STA is required for WinForms.
rem -CheckOnly / -Console run in this window so text stays readable.
echo %* | findstr /I /C:"CheckOnly" /C:"Console" >nul
if not errorlevel 1 (
  powershell -STA -NoProfile -ExecutionPolicy Bypass -File "%~dp0LakeSong-Updater.ps1" %*
  pause
  exit /b %ERRORLEVEL%
)
set "LAKESONG_BUILD=0"
for /f "tokens=3 delims=." %%B in ('ver') do set "LAKESONG_BUILD=%%B"
if %LAKESONG_BUILD% GEQ 22000 if exist "%SystemRoot%\System32\conhost.exe" (
  start "" "%SystemRoot%\System32\conhost.exe" --headless powershell -STA -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0LakeSong-Updater.ps1" %*
  exit /b 0
)
start "" powershell -STA -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0LakeSong-Updater.ps1" %*
exit /b 0
