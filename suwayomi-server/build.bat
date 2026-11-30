@echo off
setlocal
chcp 65001 >nul

rem Always run from the directory containing this script (works with double-click and non-ASCII paths)
cd /d "%~dp0"

where java >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Java not found. Please install JDK 21 and add it to PATH.
    goto :end
)

echo ==================================================
echo  Building Suwayomi-Server  ^(:server:shadowJar^)
echo ==================================================
echo.

call gradlew.bat :server:shadowJar --console=plain
if errorlevel 1 (
    echo.
    echo [FAILED] Build failed, see the log above.
    goto :end
)

echo.
echo [SUCCESS] Build finished. Output jar:
dir /b "server\build\*.jar" 2>nul
echo Location: %~dp0server\build\

:end
echo.
pause
endlocal
