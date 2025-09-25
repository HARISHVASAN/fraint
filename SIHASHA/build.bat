@echo off
REM SIHASHA Healthcare App Build Script for Windows
REM This script helps build and run the Flutter app

echo 🏥 SIHASHA Healthcare App Build Script
echo ======================================

REM Check if Flutter is installed
where flutter >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo ❌ Flutter is not installed. Please install Flutter first.
    pause
    exit /b 1
)

REM Check Flutter version
echo 📱 Flutter version:
flutter --version

REM Get dependencies
echo 📦 Getting dependencies...
flutter pub get

REM Generate Hive adapters
echo 🔧 Generating Hive adapters...
flutter packages pub run build_runner build --delete-conflicting-outputs

REM Check for errors
echo 🔍 Checking for errors...
flutter analyze

REM Run tests
echo 🧪 Running tests...
flutter test

REM Build for Android
echo 📱 Building Android APK...
flutter build apk --release

echo 📱 Building Android App Bundle...
flutter build appbundle --release

echo ✅ Build completed successfully!
echo.
echo 📁 Output files:
echo    - Android APK: build\app\outputs\flutter-apk\app-release.apk
echo    - Android AAB: build\app\outputs\bundle\release\app-release.aab
echo.
echo 🚀 To run the app:
echo    flutter run
echo.
echo 📱 To run on specific device:
echo    flutter devices
echo    flutter run -d ^<device-id^>

pause


