import Foundation

enum SecretCode: String, Equatable, Identifiable, Sendable {
    case identifiers = "*#06#"
    case editor = "*#0000#"

    var id: String { rawValue }

    var sheet: ActiveSheet {
        switch self {
        case .identifiers:
            return .identifiers
        case .editor:
            return .editor
        }
    }
}

struct DialerInput: Equatable, Sendable {
    static let maxLength = 32

    private(set) var text = ""

    var isEmpty: Bool { text.isEmpty }
    var canDelete: Bool { !text.isEmpty }

    mutating func append(_ value: String) -> SecretCode? {
        guard !value.isEmpty,
              text.count + value.count <= Self.maxLength,
              value.unicodeScalars.allSatisfy({ Self.allowedScalars.contains($0) })
        else {
            return nil
        }

        text += value
        return SecretCode(rawValue: text)
    }

    mutating func appendPlus() -> SecretCode? {
        append("+")
    }

    mutating func deleteOne() {
        guard !text.isEmpty else { return }
        text.removeLast()
    }

    mutating func clear() {
        text.removeAll()
    }

    private static let allowedScalars = CharacterSet(charactersIn: "0123456789*#+")
}
