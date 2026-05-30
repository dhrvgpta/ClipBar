import SwiftUI

@main
struct ClipBarApp: App {
    @StateObject private var manager = ClipboardManager()

    var body: some Scene {
        MenuBarExtra("ClipBar", systemImage: "paperclip") {
            if manager.history.isEmpty {
                Button("Empty") {}.disabled(true)
            } else {
                ForEach(manager.history) { item in
                    Button(item.preview) {
                        manager.copyToClipboard(item)
                    }
                }
                Divider()
                Menu("Delete Item") {
                    ForEach(manager.history) { item in
                        Button(item.preview) {
                            manager.deleteItem(item)
                        }
                    }
                }
            }
            Divider()
            Button("Clear All") {
                manager.clearHistory()
            }
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        }
    }
}
