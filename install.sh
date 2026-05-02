#!/bin/bash
# OhMyWallpaper one-shot installer.
# Designed to be run as: curl -fsSL <raw-url>/install.sh | bash
#
# Downloads the prebuilt .app from the repo, strips Gatekeeper quarantine
# (the app is unsigned), installs to /Applications, and launches it.

set -euo pipefail

GITHUB_USER="varaprasadh"
GITHUB_REPO="OhMyWallpaper"
BRANCH="main"
ASSET_NAME="OhMyWallpaper_v1.0.zip"
APP_NAME="OhMyWallpaper.app"
INSTALL_DIR="/Applications"

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[0;33m'
NC='\033[0m'

log()  { printf "${GREEN}==>${NC} %s\n" "$*"; }
warn() { printf "${YELLOW}!!!${NC} %s\n" "$*"; }
die()  { printf "${RED}xxx${NC} %s\n" "$*" >&2; exit 1; }

[ "$(uname -s)" = "Darwin" ] || die "OhMyWallpaper only runs on macOS."

DOWNLOAD_URL="https://github.com/$GITHUB_USER/$GITHUB_REPO/raw/$BRANCH/$ASSET_NAME"
TMPDIR="$(mktemp -d -t ohmywallpaper)"
trap 'rm -rf "$TMPDIR"' EXIT

log "Downloading $ASSET_NAME"
curl -fsSL -o "$TMPDIR/$ASSET_NAME" "$DOWNLOAD_URL" \
    || die "Download failed: $DOWNLOAD_URL"

log "Extracting"
ditto -x -k "$TMPDIR/$ASSET_NAME" "$TMPDIR/extract" \
    || unzip -q "$TMPDIR/$ASSET_NAME" -d "$TMPDIR/extract"

SRC_APP="$TMPDIR/extract/$APP_NAME"
[ -d "$SRC_APP" ] || die "Expected $APP_NAME inside archive."

DEST="$INSTALL_DIR/$APP_NAME"
if [ -d "$DEST" ]; then
    log "Replacing existing $DEST"
    osascript -e "tell application \"OhMyWallpaper\" to quit" >/dev/null 2>&1 || true
    rm -rf "$DEST" 2>/dev/null || sudo rm -rf "$DEST"
fi

log "Installing to $DEST"
if ! cp -R "$SRC_APP" "$INSTALL_DIR/" 2>/dev/null; then
    warn "Need admin to write to $INSTALL_DIR"
    sudo cp -R "$SRC_APP" "$INSTALL_DIR/"
fi

log "Stripping Gatekeeper quarantine (app is unsigned)"
xattr -cr "$DEST" 2>/dev/null || sudo xattr -cr "$DEST"

log "Launching"
open "$DEST"

log "Done. OhMyWallpaper is in $INSTALL_DIR."
