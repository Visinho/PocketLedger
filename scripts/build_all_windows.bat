@echo off
setlocal
cd /d "%~dp0\.."
call flutter pub get || exit /b 1
call flutter analyze || exit /b 1
call flutter test || exit /b 1
call flutter build web --release || exit /b 1
call flutter build apk --release || exit /b 1
echo.
echo Builds completed:
echo Web: build\web
echo APK: build\app\outputs\flutter-apk\app-release.apk
