import SwiftUI

struct ManagePinsView: View {
    @ObservedObject var store: PinnedTextStore
    @ObservedObject var clipboard: ClipboardManager
    @State private var draft: PinnedText?

    var body: some View {
        Group {
            if let loadError = store.loadError {
                ContentUnavailableView(
                    "Couldn’t Load Pins",
                    systemImage: "exclamationmark.triangle",
                    description: Text("\(loadError.localizedDescription) Check pins.json and reopen Clip Bar.")
                )
            } else if let draft {
                PinEditor(store: store, pin: draft) {
                    self.draft = nil
                }
            } else {
                pinList
            }
        }
        .padding()
        .frame(minWidth: 420, minHeight: 320)
    }

    private var pinList: some View {
        let recentText = clipboard.history.filter { !$0.isFile }

        return VStack(alignment: .leading, spacing: 12) {
            HStack {
                Button("New Pin") {
                    draft = PinnedText(id: UUID(), title: "", text: "")
                }
                Menu("New from Recent Text") {
                    ForEach(recentText) { item in
                        Button(item.preview) {
                            draft = PinnedText(id: UUID(), title: "", text: item.value)
                        }
                    }
                }
                .disabled(recentText.isEmpty)
            }

            if store.pins.isEmpty {
                ContentUnavailableView("No Pinned Text", systemImage: "pin")
            } else {
                List(store.pins) { pin in
                    HStack {
                        Text(pin.title)
                        Spacer()
                        Button("Edit") {
                            draft = pin
                        }
                        .accessibilityLabel("Edit \(pin.title)")
                    }
                }
            }
        }
    }
}

private struct PinEditor: View {
    @ObservedObject private var store: PinnedTextStore
    @State private var pin: PinnedText
    @State private var updateError: String?
    @FocusState private var labelFocused: Bool
    private let onDismiss: () -> Void

    init(store: PinnedTextStore, pin: PinnedText, onDismiss: @escaping () -> Void) {
        self.store = store
        _pin = State(initialValue: pin)
        self.onDismiss = onDismiss
    }

    var body: some View {
        let title = pin.title.trimmingCharacters(in: .whitespacesAndNewlines)
        let canSave = !title.isEmpty && !pin.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        VStack(alignment: .leading, spacing: 8) {
            Text("Label")
            TextField("Label", text: $pin.title, prompt: Text("Mailing address"))
                .focused($labelFocused)

            Text("Text")
            TextEditor(text: $pin.text)
                .accessibilityLabel("Text")
                .overlay {
                    RoundedRectangle(cornerRadius: 4)
                        .strokeBorder(.quaternary)
                        .allowsHitTesting(false)
                }

            if let updateError {
                Text("Couldn’t update pins. \(updateError)")
                    .foregroundStyle(.red)
            }

            HStack {
                if store.pins.contains(where: { $0.id == pin.id }) {
                    Button("Delete Pin", role: .destructive) {
                        updatePins { try store.delete(pin) }
                    }
                }
                Spacer()
                Button("Cancel", action: onDismiss)
                Button("Save") {
                    updatePins {
                        try store.save(PinnedText(id: pin.id, title: title, text: pin.text))
                    }
                }
                .disabled(!canSave)
            }
        }
        .onAppear { labelFocused = true }
    }

    private func updatePins(_ update: () throws -> Void) {
        do {
            try update()
            onDismiss()
        } catch {
            updateError = error.localizedDescription
        }
    }
}
