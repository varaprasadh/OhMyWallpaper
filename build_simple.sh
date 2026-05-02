#!/bin/bash

# Simple build script for OhMyWallpaper

APP_NAME="OhMyWallpaper"
BUILD_DIR="build"

# Clean and create build directory
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Compile the app
echo "Compiling app..."
swiftc ContentView.swift OhMyWallpaperApp.swift \
    -o "$BUILD_DIR/$APP_NAME" \
    -framework SwiftUI \
    -framework AppKit \
    -framework UniformTypeIdentifiers \
    -target arm64-apple-macos13.0 \
    -parse-as-library

# Create app bundle
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Copy executable
cp "$BUILD_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/"

# Copy Info.plist
cp Info.plist "$APP_BUNDLE/Contents/"

# Make executable
chmod +x "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

# Sign the app
codesign --force --deep --sign - "$APP_BUNDLE"

echo "Build complete!"
echo "App location: $APP_BUNDLE"
echo ""
echo "To run the app:"
echo "open \"$APP_BUNDLE\""
