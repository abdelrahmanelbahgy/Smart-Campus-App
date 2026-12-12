@echo off
cd /d "%~dp0"
call flutter pub get
if errorlevel 1 goto failed
call flutter run -d chrome --dart-define=DEMO_MODE=true
if errorlevel 1 goto failed
exit /b 0
:failed
echo.
echo Could not run Smart Campus. Check Flutter setup and docs/SETUP_AR.md.
pause
exit /b 1
