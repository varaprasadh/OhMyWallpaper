#!/bin/bash

# Build script for OhMyWallpaper

APP_NAME="OhMyWallpaper"
BUNDLE_ID="com.ohmywallpaper.OhMyWallpaper"
BUILD_DIR="build"

# Clean build directory
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Create a Package.swift for proper compilation
cat > Package.swift << 'EOF'
// swift-tools-version:5.7
import PackageDescription

let package = Package(
    name: "OhMyWallpaper",
    platforms: [.macOS(.v13)],
    products: [
        .executable(name: "OhMyWallpaper", targets: ["OhMyWallpaper"])
    ],
    targets: [
        .executableTarget(
            name: "OhMyWallpaper",
            path: ".",
            sources: ["ContentView.swift", "OhMyWallpaperApp.swift"]
        )
    ]
)
EOF

# Build using Swift Package Manager
echo "Building with Swift Package Manager..."
swift build -c release

# Copy the built executable
cp .build/release/OhMyWallpaper "$BUILD_DIR/"

# Create app bundle structure
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Copy executable
cp "$BUILD_DIR/OhMyWallpaper" "$APP_BUNDLE/Contents/MacOS/"

# Copy Info.plist
cp Info.plist "$APP_BUNDLE/Contents/"

echo "App bundle created at: $APP_BUNDLE"
echo "To run the app, open: $APP_BUNDLE"

# Make executable
chmod +x "$APP_BUNDLE/Contents/MacOS/OhMyWallpaper"

# Sign the app (required for macOS)
codesign --force --deep --sign - "$APP_BUNDLE"

echo "Build complete!"
