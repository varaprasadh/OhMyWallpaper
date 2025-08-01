#!/bin/bash

# Build script for Image to PNG Converter

APP_NAME="Image to PNG Converter"
BUNDLE_ID="com.yourcompany.ImageToPNGConverter"
BUILD_DIR="build"

# Clean build directory
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Create a Package.swift for proper compilation
cat > Package.swift << 'EOF'
// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "ImageToPNGConverter",
    platforms: [.macOS(.v12)],
    products: [
        .executable(name: "ImageToPNGConverter", targets: ["ImageToPNGConverter"])
    ],
    targets: [
        .executableTarget(
            name: "ImageToPNGConverter",
            path: ".",
            sources: ["ContentView.swift", "ImageToPNGConverterApp.swift"]
        )
    ]
)
EOF

# Build using Swift Package Manager
echo "Building with Swift Package Manager..."
swift build -c release

# Copy the built executable
cp .build/release/ImageToPNGConverter "$BUILD_DIR/"

# Create app bundle structure
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APP_BUNDLE/Contents/Resources"

# Copy executable
cp "$BUILD_DIR/ImageToPNGConverter" "$APP_BUNDLE/Contents/MacOS/"

# Copy Info.plist
cp Info.plist "$APP_BUNDLE/Contents/"

# Create a simple icon (optional)
echo "App bundle created at: $APP_BUNDLE"
echo "To run the app, open: $APP_BUNDLE"

# Make executable
chmod +x "$APP_BUNDLE/Contents/MacOS/ImageToPNGConverter"

# Sign the app (required for macOS)
codesign --force --deep --sign - "$APP_BUNDLE"

echo "Build complete!"