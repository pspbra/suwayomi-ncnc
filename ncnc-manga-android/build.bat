@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo Building Android Release APK...
call gradlew.bat :app:assembleRelease
if %errorlevel% neq 0 goto :error

echo.
echo Android Release build succeeded!
echo Output directory: app\build\outputs\apk\release
pause
exit /b 0

:error
echo.
echo Android Release build failed with exit code %errorlevel%.
pause
exit /b %errorlevel%
