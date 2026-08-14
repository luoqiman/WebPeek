import SwiftUI

@main
struct WebPeekApp: App {
    var body: some Scene {
        WindowGroup("WebPeek") {
            ContentView()
        }
        .defaultSize(width: 980, height: 680)
        .commands {
            CommandGroup(replacing: .newItem) {}
        }
    }
}
