@echo off
setlocal
cd /d "%~dp0\.."
where flutter >nul 2>nul
if errorlevel 1 (
  echo Flutter was not found in PATH.
  echo Open a terminal where flutter --version works, then run this script again.
  exit /b 1
)
echo Generating web and Android platform files...
call flutter create . --platforms=web,android --org com.pocketledger --project-name pocket_ledger
if errorlevel 1 exit /b 1
call flutter pub get
if errorlevel 1 exit /b 1
echo.
echo Setup complete. Starting PocketLedger in Chrome...
call flutter run -d chrome
