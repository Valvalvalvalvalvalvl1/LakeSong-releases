@echo off
rem LakeSong Updater. Keep this file and LakeSong-Updater.ps1 in the same folder as LakeSong.exe.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0LakeSong-Updater.ps1" %*
echo.
pause
