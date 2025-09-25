#!/bin/bash

# SIHASHA Healthcare App Build Script
# This script helps build and run the Flutter app

echo "🏥 SIHASHA Healthcare App Build Script"
echo "======================================"

# Check if Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter is not installed. Please install Flutter first."
    exit 1
fi

# Check Flutter version
echo "📱 Flutter version:"
flutter --version

# Get dependencies
echo "📦 Getting dependencies..."
flutter pub get

# Generate Hive adapters
echo "🔧 Generating Hive adapters..."
flutter packages pub run build_runner build --delete-conflicting-outputs

# Check for errors
echo "🔍 Checking for errors..."
flutter analyze

# Run tests
echo "🧪 Running tests..."
flutter test

# Build for different platforms
echo "🏗️ Building for different platforms..."

# Android APK
echo "📱 Building Android APK..."
flutter build apk --release

# Android App Bundle
echo "📱 Building Android App Bundle..."
flutter build appbundle --release

# iOS (if on macOS)
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "🍎 Building iOS app..."
    flutter build ios --release
fi

# Web (if needed)
echo "🌐 Building web version..."
flutter build web

echo "✅ Build completed successfully!"
echo ""
echo "📁 Output files:"
echo "   - Android APK: build/app/outputs/flutter-apk/app-release.apk"
echo "   - Android AAB: build/app/outputs/bundle/release/app-release.aab"
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "   - iOS: build/ios/iphoneos/Runner.app"
fi
echo "   - Web: build/web/"
echo ""
echo "🚀 To run the app:"
echo "   flutter run"
echo ""
echo "📱 To run on specific device:"
echo "   flutter devices"
echo "   flutter run -d <device-id>"


