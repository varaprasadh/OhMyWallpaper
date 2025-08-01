# Image to PNG Converter

A simple Mac app for converting images to PNG format and saving them to the SureMDM wallpapers folder.

## Features

- Drag and drop image support
- Image preview
- Automatic PNG conversion
- Saves as `laptopsizes_ls.png` to `/Library/Application Support/SureMDMNixMac/wallpapers/`

## Building the App

### Using Xcode (Recommended)

1. Open Xcode
2. Create a new SwiftUI project
3. Replace the generated files with the provided Swift files
4. Build and run

### Using Command Line

```bash
cd ImageToPNGConverter
./build.sh
```

The app will be created in the `build` directory.

## Usage

1. Launch the app
2. Drag and drop an image onto the window
3. Preview the image
4. Click "OK" to convert and save
5. Click "Clear" to reset

## Permissions

The app requires write access to `/Library/Application Support/SureMDMNixMac/wallpapers/`. You may need to run with appropriate permissions or modify the app's entitlements.

## Note

The app is sandboxed by default. For production use, you may want to adjust the entitlements based on your security requirements.