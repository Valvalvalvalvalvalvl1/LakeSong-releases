@echo off
rem LakeSong Updater. Keep this file and LakeSong-Updater.ps1 in the same folder as LakeSong.exe.
rem Success closes cleanly with no pause. Pause only on failure, or for -CheckOnly
rem so the report stays readable.
rem Self-update: the .ps1 stages downloaded updater files as .new files;
rem the final line below swaps them in after the .ps1 has exited. The swap
rem and exit stay on one line because cmd.exe reads a batch file by byte
rem offset: replacing this file mid-run is only safe once the whole line
rem is already parsed and no further lines are read from the new file.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0LakeSong-Updater.ps1" %*
set RC=%ERRORLEVEL%
if not "%RC%"=="0" (echo. & pause)
if "%RC%"=="0" echo %* | findstr /I /C:"CheckOnly" >nul && pause
if exist "%~dp0LakeSong-Updater.ps1.new" if exist "%~dp0LakeSong-Updater.bat.new" (move /y "%~dp0LakeSong-Updater.ps1.new" "%~dp0LakeSong-Updater.ps1" >nul && move /y "%~dp0LakeSong-Updater.bat.new" "%~dp0LakeSong-Updater.bat" >nul && echo Updater self-update applied. Next run uses the new updater.) & exit /b %RC%
