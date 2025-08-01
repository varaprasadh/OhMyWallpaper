#!/bin/bash

# Simple build script for Image to PNG Converter

APP_NAME="wallset-mdm"
BUILD_DIR="build"

# Clean and create build directory
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Compile the app
echo "Compiling app..."
swiftc main.swift \
    -o "$BUILD_DIR/wallset-mdm" \
    -framework SwiftUI \
    -framework AppKit \
    -framework UniformTypeIdentifiers \
    -target arm64-apple-macos12.0 \
    -parse-as-library

# Create app bundle
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Copy executable
cp "$BUILD_DIR/wallset-mdm" "$APP_BUNDLE/Contents/MacOS/"

# Copy Info.plist
cp Info.plist "$APP_BUNDLE/Contents/"

# Make executable
chmod +x "$APP_BUNDLE/Contents/MacOS/wallset-mdm"

# Sign the app
codesign --force --deep --sign - "$APP_BUNDLE"

echo "Build complete!"
echo "App location: $APP_BUNDLE"
echo ""
echo "To run the app:"
echo "open \"$APP_BUNDLE\""