import Combine
import Foundation

enum ActiveSheet: String, Identifiable, Sendable {
    case identifiers
    case editor

    var id: String { rawValue }
}

@MainActor
final class PhoneModel: ObservableObject {
    @Published private(set) var input = DialerInput()
    @Published private(set) var identifiers: Identifiers
    @Published var activeSheet: ActiveSheet?

    private let store: IdentifierStore

    init(store: IdentifierStore = IdentifierStore()) {
        self.store = store

        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--reset-identifiers") {
            try? store.resetToDemo()
        }
        #endif

        identifiers = store.load()
    }

    var inputText: String { input.text }
    var canDelete: Bool { input.canDelete }
    var canCall: Bool {
        guard !input.isEmpty else { return false }
        return SecretCode(rawValue: input.text) == nil
    }

    var dialURL: URL? {
        guard canCall else { return nil }
        let allowed = CharacterSet(charactersIn: "+0123456789*#")
        guard let encoded = input.text.addingPercentEncoding(withAllowedCharacters: allowed) else {
            return nil
        }
        return URL(string: "tel:\(encoded)")
    }

    func append(_ value: String) {
        if let code = input.append(value) {
            input.clear()
            activeSheet = code.sheet
        }
    }

    func appendPlus() {
        if let code = input.appendPlus() {
            input.clear()
            activeSheet = code.sheet
        }
    }

    /// Long-pressing 0 first enters a 0 on touch-down. If the hold completes,
    /// replace that just-entered 0 with + rather than leaving "0+".
    func replaceTrailingZeroWithPlus() {
        guard input.text.last == "0" else { return }
        input.deleteOne()
        input.appendPlus()
    }

    func deleteOne() {
        input.deleteOne()
    }

    func clear() {
        input.clear()
    }

    func saveIdentifiers(_ identifiers: Identifiers) throws {
        try store.save(identifiers)
        self.identifiers = identifiers
    }
}
