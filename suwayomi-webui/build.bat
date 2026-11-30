@echo off
chcp 65001 >nul
cd /d "%~dp0"

where pnpm >nul 2>nul
if not errorlevel 1 goto :run_build

set "SHIM_DIR=%~dp0.pnpm-shim"
if not exist "%SHIM_DIR%" mkdir "%SHIM_DIR%"

where corepack >nul 2>nul
if not errorlevel 1 goto :shim_corepack

where npx >nul 2>nul
if not errorlevel 1 goto :shim_npx

echo Neither pnpm, corepack, nor npx was found in PATH.
goto :error

:shim_corepack
> "%SHIM_DIR%\pnpm.cmd" echo @echo off
>> "%SHIM_DIR%\pnpm.cmd" echo call corepack pnpm %%*
set "PATH=%SHIM_DIR%;%PATH%"
goto :run_build

:shim_npx
> "%SHIM_DIR%\pnpm.cmd" echo @echo off
>> "%SHIM_DIR%\pnpm.cmd" echo call npx --yes pnpm@11.1.2 %%*
set "PATH=%SHIM_DIR%;%PATH%"
goto :run_build

:run_build
echo [1/4] Running TypeScript check...
call pnpm tsc
if %errorlevel% neq 0 goto :error

echo [2/4] Running lint...
call pnpm lint
if %errorlevel% neq 0 goto :error

echo [3/4] Building WebUI...
call pnpm build
if %errorlevel% neq 0 goto :error

echo [4/4] Packaging WebUI zip...
set "REV=r0"
if exist "build\revision" set /p REV=<"build\revision"
if not exist "buildZip" mkdir "buildZip"
set "ZIP_PATH=buildZip\Suwayomi-WebUI-%REV%.zip"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Compress-Archive -Path 'build\*' -DestinationPath '%ZIP_PATH%' -Force"
if %errorlevel% neq 0 goto :error

if exist "%~dp0.pnpm-shim" rmdir /s /q "%~dp0.pnpm-shim"
echo.
echo WebUI build and packaging succeeded!
echo Output zip: %~dp0%ZIP_PATH%
pause
exit /b 0

:error
if exist "%~dp0.pnpm-shim" rmdir /s /q "%~dp0.pnpm-shim"
echo.
echo WebUI build failed with exit code %errorlevel%.
pause
exit /b %errorlevel%
