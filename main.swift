import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var droppedImage: NSImage?
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var isProcessing = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Drop Image Here")
                .font(.title)
                .foregroundColor(.secondary)
            
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 400, height: 300)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(style: StrokeStyle(lineWidth: 2, dash: [10]))
                            .foregroundColor(.gray)
                    )
                    .onDrop(of: [.image], isTargeted: nil) { providers in
                        loadImage(from: providers)
                        return true
                    }
                
                if let image = droppedImage {
                    Image(nsImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 380, maxHeight: 280)
                } else {
                    VStack {
                        Image(systemName: "photo.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        Text("Drag and drop an image")
                            .foregroundColor(.gray)
                    }
                }
            }
            
            HStack(spacing: 20) {
                Button("Clear") {
                    droppedImage = nil
                }
                .buttonStyle(.bordered)
                .disabled(droppedImage == nil || isProcessing)
                
                Button("OK") {
                    processImage()
                }
                .buttonStyle(.borderedProminent)
                .disabled(droppedImage == nil || isProcessing)
            }
            
            if isProcessing {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .scaleEffect(0.8)
            }
        }
        .padding(40)
        .frame(width: 500, height: 450)
        .alert("wallset-mdm", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func loadImage(from providers: [NSItemProvider]) {
        guard let provider = providers.first else { return }
        
        provider.loadItem(forTypeIdentifier: UTType.image.identifier, options: nil) { (item, error) in
            guard let url = item as? URL else { return }
            
            DispatchQueue.main.async {
                if let image = NSImage(contentsOf: url) {
                    self.droppedImage = image
                }
            }
        }
    }
    
    private func processImage() {
        guard let image = droppedImage else { return }
        
        isProcessing = true
        
        DispatchQueue.global(qos: .userInitiated).async {
            let success = self.saveImageAsPNG(image)
            
            DispatchQueue.main.async {
                self.isProcessing = false
                if success {
                    self.alertMessage = "Image successfully converted and saved!"
                    self.droppedImage = nil
                } else {
                    self.alertMessage = "Failed to save image. Please check permissions."
                }
                self.showAlert = true
            }
        }
    }
    
    private func saveImageAsPNG(_ image: NSImage) -> Bool {
        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let pngData = bitmap.representation(using: .png, properties: [:]) else {
            return false
        }
        
        let destinationPath = "/Library/Application Support/SureMDMNixMac/wallpapers"
        let fileName = "laptopsizes_ls.png"
        let fullPath = (destinationPath as NSString).appendingPathComponent(fileName)
        
        // Create directory if it doesn't exist
        let fileManager = FileManager.default
        do {
            if !fileManager.fileExists(atPath: destinationPath) {
                try fileManager.createDirectory(atPath: destinationPath, 
                                              withIntermediateDirectories: true, 
                                              attributes: nil)
            }
            
            // Write PNG data
            try pngData.write(to: URL(fileURLWithPath: fullPath))
            
            // Refresh wallpaper by killing WallpaperAgent
            let task = Process()
            task.launchPath = "/usr/bin/killall"
            task.arguments = ["WallpaperAgent"]
            task.launch()
            task.waitUntilExit()
            
            return true
        } catch {
            print("Error saving image: \(error)")
            return false
        }
    }
}

@main
struct WallsetMDMApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 500, minHeight: 450)
                .fixedSize()
        }
    }
}