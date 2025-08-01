#!/bin/bash

# Download and Run Script for wallset-mdm
# This script downloads the app from GitHub and runs it bypassing Gatekeeper

# Configuration
GITHUB_USER="varaprasadh2"
GITHUB_REPO="temporary"
RELEASE_TAG="latest"  # or specific version like "v1.0"
ASSET_NAME="wallset-mdm_v1.0.zip"  # or .dmg

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "🚀 wallset-mdm Download and Run Script"
echo "======================================"

# Function to download from GitHub releases
download_from_release() {
    echo -e "${GREEN}Downloading from GitHub releases...${NC}"
    
    if [ "$RELEASE_TAG" = "latest" ]; then
        DOWNLOAD_URL="https://github.com/$GITHUB_USER/$GITHUB_REPO/releases/latest/download/$ASSET_NAME"
    else
        DOWNLOAD_URL="https://github.com/$GITHUB_USER/$GITHUB_REPO/releases/download/$RELEASE_TAG/$ASSET_NAME"
    fi
    
    curl -L -o "$ASSET_NAME" "$DOWNLOAD_URL"
}

# Function to download from direct URL
download_from_url() {
    local URL="$1"
    local FILENAME=$(basename "$URL")
    echo -e "${GREEN}Downloading from direct URL...${NC}"
    curl -L -o "$FILENAME" "$URL"
    ASSET_NAME="$FILENAME"
}

# Main download logic
if [ $# -eq 1 ]; then
    # If a URL is provided as argument, use it
    download_from_url "$1"
else
    # Otherwise, download from GitHub releases
    download_from_release
fi

# Check if download was successful
if [ ! -f "$ASSET_NAME" ]; then
    echo -e "${RED}Error: Failed to download the file${NC}"
    exit 1
fi

echo -e "${GREEN}Download complete!${NC}"

# Extract based on file type
if [[ "$ASSET_NAME" == *.zip ]]; then
    echo "Extracting ZIP file..."
    unzip -q "$ASSET_NAME"
    APP_PATH="wallset-mdm.app"
elif [[ "$ASSET_NAME" == *.dmg ]]; then
    echo "Mounting DMG file..."
    # Mount the DMG
    MOUNT_POINT=$(hdiutil attach "$ASSET_NAME" | grep -o '/Volumes/.*' | head -1)
    # Copy the app
    cp -R "$MOUNT_POINT"/*.app ./
    # Unmount
    hdiutil detach "$MOUNT_POINT" -quiet
    APP_PATH="wallset-mdm.app"
else
    echo -e "${RED}Error: Unsupported file type${NC}"
    exit 1
fi

# Check if app exists
if [ ! -d "$APP_PATH" ]; then
    # Try to find the app in build directory
    if [ -d "build/$APP_PATH" ]; then
        APP_PATH="build/$APP_PATH"
    else
        echo -e "${RED}Error: App not found after extraction${NC}"
        exit 1
    fi
fi

echo -e "${GREEN}Removing Gatekeeper quarantine attributes...${NC}"
# Remove quarantine attributes to bypass Gatekeeper
xattr -cr "$APP_PATH"

echo -e "${GREEN}Launching wallset-mdm...${NC}"
# Run the app directly
"$APP_PATH/Contents/MacOS/wallset-mdm" &

echo -e "${GREEN}✅ App launched successfully!${NC}"
echo ""
echo "Note: The app is running in the background."
echo "You can close this terminal window."

# Optional: Clean up downloaded file
read -p "Do you want to remove the downloaded file? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -f "$ASSET_NAME"
    echo "Downloaded file removed."
fi