import SwiftUI
import Combine

var MAX_CLIPBOARD_COUNT = 50

struct ClipboardItem: Identifiable, Equatable {
    let id = UUID()
    let value: String
    let isFile: Bool
    
    var preview: String {
        if isFile {
            return "File: " + (URL(string: value)?.lastPathComponent ?? "Unknown")
        }
        let flat = value.replacingOccurrences(of: "\n", with: " ")
        let trimmed = flat.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count > 40 {
            return String(trimmed.prefix(40)) + "..."
        }
        return trimmed
    }
}

class ClipboardManager: ObservableObject {
    @Published var history: [ClipboardItem] = []
    private let pasteboard: NSPasteboard
    private var lastChangeCount: Int
    private var timer: AnyCancellable?

    init(pasteboard: NSPasteboard = .general) {
        self.pasteboard = pasteboard
        lastChangeCount = pasteboard.changeCount
        timer = Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.checkClipboard()
            }
    }

    func checkClipboard() {
        guard pasteboard.changeCount != lastChangeCount else { return }
        lastChangeCount = pasteboard.changeCount

        if let fileUrls = pasteboard.readObjects(forClasses: [NSURL.self], options: nil) as? [URL], !fileUrls.isEmpty {
            updateHistory(with: fileUrls[0].absoluteString, isFile: true)
            return
        }

        if let str = pasteboard.string(forType: .string) {
            let trimmed = str.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                updateHistory(with: str, isFile: false)
            }
        }
    }
    
    private func updateHistory(with value: String, isFile: Bool) {
        if let index = history.firstIndex(where: { $0.value == value }) {
            history.remove(at: index)
        }
        history.insert(ClipboardItem(value: value, isFile: isFile), at: 0)
        if history.count > MAX_CLIPBOARD_COUNT {
            history.removeLast()
        }
    }

    @discardableResult
    func copyToClipboard(_ item: ClipboardItem) -> Bool {
        let fileURL = item.isFile ? URL(string: item.value) : nil
        return writeToClipboard(item.value, fileURL: fileURL)
    }

    func copyToClipboard(_ text: String) -> Bool {
        writeToClipboard(text, fileURL: nil)
    }

    private func writeToClipboard(_ text: String, fileURL: URL?) -> Bool {
        pasteboard.clearContents()
        let copied: Bool
        if let fileURL {
            copied = pasteboard.writeObjects([fileURL as NSURL])
        } else {
            copied = pasteboard.setString(text, forType: .string)
        }
        lastChangeCount = pasteboard.changeCount
        return copied
    }

    func deleteItem(_ item: ClipboardItem) {
        history.removeAll { $0.id == item.id }
    }
    
    func clearHistory() {
        history.removeAll()
    }
}
