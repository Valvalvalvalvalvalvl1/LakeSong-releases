@echo off
rem LakeSong Updater. Keep this file and LakeSong-Updater.ps1 in the same folder as LakeSong.exe.
rem Success closes cleanly with no pause. Pause only on failure, or for -CheckOnly
rem so the report stays readable.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0LakeSong-Updater.ps1" %*
set RC=%ERRORLEVEL%
if not "%RC%"=="0" (
  echo.
  pause
  exit /b %RC%
)
echo %* | findstr /I /C:"CheckOnly" >nul && pause
exit /b 0
