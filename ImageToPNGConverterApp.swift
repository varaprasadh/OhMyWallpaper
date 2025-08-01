import SwiftUI

@main
struct ImageToPNGConverterApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 500, minHeight: 450)
                .fixedSize()
        }
        .windowResizability(.contentSize)
    }
}