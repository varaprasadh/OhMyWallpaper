#!/bin/bash

APP_NAME="OhMyWallpaper"
DMG_NAME="OhMyWallpaper"
VERSION="1.0"

echo "Creating DMG installer..."

# Create a temporary directory for DMG contents
DMG_TEMP="dmg_temp"
rm -rf "$DMG_TEMP"
mkdir -p "$DMG_TEMP"

# Copy app to temp directory
cp -R "build/$APP_NAME.app" "$DMG_TEMP/"

# Create a symlink to Applications
ln -s /Applications "$DMG_TEMP/Applications"

# Create README file
cat > "$DMG_TEMP/README.txt" << EOF
OhMyWallpaper v$VERSION
================================

INSTALLATION:
1. Drag "OhMyWallpaper" to the Applications folder
2. Double-click to run from Applications

FIRST RUN:
- Right-click the app and select "Open"
- Click "Open" in the security dialog
- This is only needed the first time

USAGE:
1. Drag and drop any image onto the window
2. Preview the image
3. Click "OK" to convert and save

The image will be saved as:
/Library/Application Support/SureMDMNixMac/wallpapers/laptopsizes_ls.png

Note: Admin permissions may be required for the destination folder.

================================
EOF

# Create DMG
hdiutil create -volname "$DMG_NAME" -srcfolder "$DMG_TEMP" -ov -format UDZO "${DMG_NAME}_v${VERSION}.dmg"

# Clean up
rm -rf "$DMG_TEMP"

echo "DMG created: ${DMG_NAME}_v${VERSION}.dmg"
