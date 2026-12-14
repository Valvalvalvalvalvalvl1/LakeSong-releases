@echo off
rem LakeSong Updater. Keep LakeSong-Updater.bat, LakeSong-Updater.ps1,
rem and LakeSong-Updater.vbs in the same folder as LakeSong.exe.
rem Preferred launcher is LakeSong-Updater.vbs: it shows only the
rem small LakeSong Updater window, with no cmd window at all.
rem This .bat is retained for compatibility; a brief cmd flash is
rem inherent to .bat files. It starts the updater window hidden-
rem console and exits immediately. No "Press any key" pause.
rem -CheckOnly / -Console run in this window so text stays readable.
echo %* | findstr /I /C:"CheckOnly" /C:"Console" >nul
if not errorlevel 1 (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0LakeSong-Updater.ps1" %*
  pause
  exit /b %ERRORLEVEL%
)
start "" /min powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0LakeSong-Updater.ps1" %*
exit /b 0
