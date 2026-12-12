@echo off
cd /d "%~dp0"
call flutter pub get
if errorlevel 1 goto failed
call flutter run -d chrome --dart-define=DEMO_MODE=false
if errorlevel 1 goto failed
exit /b 0
:failed
echo.
echo Could not run Smart Campus. Read docs/HANDOVER_AR.md for setup help.
pause
exit /b 1
