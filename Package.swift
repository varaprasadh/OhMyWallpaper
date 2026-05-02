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
