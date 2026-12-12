import Combine
import Foundation

struct PinnedText: Codable, Identifiable {
    let id: UUID
    var title: String
    var text: String
}

final class PinnedTextStore: ObservableObject {
    @Published private(set) var pins: [PinnedText]
    let loadError: Error?
    private let fileURL: URL

    init(fileURL: URL = URL.applicationSupportDirectory
        .appending(path: "ClipBar", directoryHint: .isDirectory)
        .appending(path: "pins.json")) {
        self.fileURL = fileURL
        do {
            pins = try JSONDecoder().decode([PinnedText].self, from: Data(contentsOf: fileURL))
            loadError = nil
        } catch CocoaError.fileReadNoSuchFile {
            pins = []
            loadError = nil
        } catch {
            pins = []
            loadError = error
        }
    }

    func save(_ pin: PinnedText) throws {
        var updatedPins = pins
        if let index = updatedPins.firstIndex(where: { $0.id == pin.id }) {
            updatedPins[index] = pin
        } else {
            updatedPins.insert(pin, at: 0)
        }
        try persist(updatedPins)
    }

    func delete(_ pin: PinnedText) throws {
        try persist(pins.filter { $0.id != pin.id })
    }

    private func persist(_ updatedPins: [PinnedText]) throws {
        if let loadError { throw loadError }

        let data = try JSONEncoder().encode(updatedPins)
        try FileManager.default.createDirectory(
            at: fileURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try data.write(to: fileURL, options: .atomic)
        pins = updatedPins
    }
}
