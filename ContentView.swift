import SwiftUI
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
        .alert("OhMyWallpaper", isPresented: $showAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func loadImage(from providers: [NSItemProvider]) {
        guard let provider = providers.first else { return }

        let setImage: (NSImage) -> Void = { image in
            DispatchQueue.main.async { self.droppedImage = image }
        }

        provider.loadItem(forTypeIdentifier: UTType.image.identifier, options: nil) { (item, _) in
            if let url = item as? URL, let image = NSImage(contentsOf: url) {
                setImage(image)
            } else if let data = item as? Data, let image = NSImage(data: data) {
                setImage(image)
            } else if let image = item as? NSImage {
                setImage(image)
            }
        }
    }

    private func processImage() {
        guard let image = droppedImage else { return }

        isProcessing = true

        DispatchQueue.global(qos: .userInitiated).async {
            let result = self.saveImageAsPNG(image)

            DispatchQueue.main.async {
                self.isProcessing = false
                switch result {
                case .success:
                    self.alertMessage = "Image successfully converted and saved!"
                    self.droppedImage = nil
                case .failure(let error):
                    self.alertMessage = "Failed to save image: \(error.localizedDescription)"
                }
                self.showAlert = true
            }
        }
    }

    private enum SaveError: LocalizedError {
        case encodingFailed

        var errorDescription: String? {
            switch self {
            case .encodingFailed: return "Could not encode image as PNG."
            }
        }
    }

    private func saveImageAsPNG(_ image: NSImage) -> Result<Void, Error> {
        guard let tiffData = image.tiffRepresentation,
              let bitmap = NSBitmapImageRep(data: tiffData),
              let pngData = bitmap.representation(using: .png, properties: [:]) else {
            return .failure(SaveError.encodingFailed)
        }

        let destinationPath = "/Library/Application Support/SureMDMNixMac/wallpapers"
        let fileName = "laptopsizes_ls.png"
        let fullPath = (destinationPath as NSString).appendingPathComponent(fileName)

        let fileManager = FileManager.default
        do {
            if !fileManager.fileExists(atPath: destinationPath) {
                try fileManager.createDirectory(atPath: destinationPath,
                                                withIntermediateDirectories: true,
                                                attributes: nil)
            }

            try pngData.write(to: URL(fileURLWithPath: fullPath))

            let task = Process()
            task.launchPath = "/usr/bin/killall"
            task.arguments = ["WallpaperAgent"]
            try? task.run()
            task.waitUntilExit()

            return .success(())
        } catch {
            NSLog("wallset-mdm save error: \(error)")
            return .failure(error)
        }
    }
}