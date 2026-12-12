import SwiftUI

@main
struct ClipBarApp: App {
    @StateObject private var manager = ClipboardManager()
    @StateObject private var pinStore = PinnedTextStore()
    @Environment(\.openWindow) private var openWindow

    var body: some Scene {
        MenuBarExtra("ClipBar", systemImage: "paperclip") {
            Section("Pinned") {
                if pinStore.loadError != nil {
                    Text("Couldn’t load pins")
                }
                ForEach(pinStore.pins) { pin in
                    Button(pin.title) {
                        copyPin(pin)
                    }
                }
                Button("Manage") {
                    openWindow(id: "manage-pins")
                    NSApplication.shared.activate()
                }
            }
            Divider()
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
            Button("Clear History") {
                manager.clearHistory()
            }
            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
        }

        Window("Manage Pins", id: "manage-pins") {
            ManagePinsView(store: pinStore, clipboard: manager)
        }
        .defaultLaunchBehavior(.suppressed)
        .restorationBehavior(.disabled)
    }

    private func copyPin(_ pin: PinnedText) {
        guard !manager.copyToClipboard(pin.text) else { return }

        let alert = NSAlert()
        alert.messageText = "Couldn’t Copy Pin"
        alert.informativeText = "Choose the pin again to retry."
        NSApplication.shared.activate()
        alert.runModal()
    }
}
