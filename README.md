# OhMyWallpaper

A tiny macOS app that converts a dropped image to PNG and saves it as
`/Library/Application Support/SureMDMNixMac/wallpapers/laptopsizes_ls.png` —
the file the SureMDM agent reads when it forces a managed wallpaper.

Drop image → click **OK** → SureMDM picks up the new wallpaper on its next
sync (the app also `killall WallpaperAgent` to nudge an immediate refresh).

## Install (one command)

```bash
curl -fsSL https://raw.githubusercontent.com/varaprasadh/OhMyWallpaper/main/install.sh | bash
```

What that does:

1. Downloads `OhMyWallpaper_v1.0.zip` from this repo
2. Unzips it
3. Strips the Gatekeeper quarantine xattr (the app is **unsigned** — see
   [Security note](#security-note))
4. Copies `OhMyWallpaper.app` to `/Applications` (prompts for `sudo` if
   `/Applications` is not user-writable, or if a previous install needs to be
   replaced)
5. Launches the app

To install without launching, download the script first:

```bash
curl -fsSLO https://raw.githubusercontent.com/varaprasadh/OhMyWallpaper/main/install.sh
less install.sh   # always read scripts before piping to bash
bash install.sh
```

## Usage

1. Drag and drop an image onto the window
2. Click **OK** to convert and save
3. Click **Clear** to reset

The save target (`/Library/Application Support/SureMDMNixMac/wallpapers/`) is
owned by `root`. The first time you save, the app will fail with a permission
error unless that directory is already writable by your user (it usually is on
a SureMDM-managed Mac because the agent created it). On a non-managed Mac,
pre-create the directory once with:

```bash
sudo mkdir -p "/Library/Application Support/SureMDMNixMac/wallpapers"
sudo chgrp admin "/Library/Application Support/SureMDMNixMac/wallpapers"
sudo chmod g+w   "/Library/Application Support/SureMDMNixMac/wallpapers"
```

## Build from source

```bash
./build.sh
```

Produces `build/OhMyWallpaper.app`. Requires Xcode command line tools and
Swift 5.7+ (macOS 13 deployment target).

## Security note

The released `.app` is **ad-hoc signed only** (`codesign --sign -`), not signed
with an Apple Developer ID and not notarized. The installer therefore strips
the Gatekeeper quarantine attribute (`xattr -cr`) so the app can launch
without a "cannot be opened" dialog.

This is fine for an internal tool that you build and distribute yourself, but
it means anyone running the install command is trusting:

- this repo / this account, and
- that the bytes in `OhMyWallpaper_v1.0.zip` haven't been tampered with.

If you fork this for wider distribution, enroll in the Apple Developer Program
($99/yr), sign with `Developer ID Application`, notarize with
`xcrun notarytool`, and drop the `xattr` step from `install.sh`.

## Files

| File | Purpose |
|---|---|
| `OhMyWallpaperApp.swift` | `@main` SwiftUI entry point |
| `ContentView.swift` | Drag-drop UI + PNG save logic |
| `Info.plist` | Bundle metadata (id `com.ohmywallpaper.OhMyWallpaper`) |
| `OhMyWallpaper.entitlements` | Sandbox off; user-selected file r/w |
| `build.sh` | SwiftPM-based release build → `.app` bundle |
| `build_simple.sh` | Single-call `swiftc` build (no SwiftPM) |
| `create_dmg.sh` | Wraps the built `.app` into a `.dmg` |
| `install.sh` | One-shot installer for end users |
| `OhMyWallpaper_v1.0.zip` | Prebuilt `.app` consumed by `install.sh` |
