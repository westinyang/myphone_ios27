import Foundation

struct Identifiers: Codable, Equatable, Sendable {
    var serialNumber: String
    var imei1: String
    var imei2: String

    static let demo = Identifiers(
        serialNumber: "DEMO-SN-00000001",
        imei1: "000000000000001",
        imei2: "000000000000002"
    )
}

struct IdentifierDraft: Equatable, Sendable {
    var serialNumber: String
    var imei1: String
    var imei2: String

    init(identifiers: Identifiers) {
        serialNumber = identifiers.serialNumber
        imei1 = identifiers.imei1
        imei2 = identifiers.imei2
    }

    init(serialNumber: String, imei1: String, imei2: String) {
        self.serialNumber = serialNumber
        self.imei1 = imei1
        self.imei2 = imei2
    }

    var normalized: Identifiers {
        Identifiers(
            serialNumber: IdentifierRules.normalized(serialNumber),
            imei1: IdentifierRules.normalized(imei1),
            imei2: IdentifierRules.normalized(imei2)
        )
    }
}

enum IdentifierField: String, CaseIterable, Hashable, Sendable {
    case serialNumber
    case imei1
    case imei2

    /// Serial numbers are an Android concept; only the two IMEI fields are
    /// user-editable in this iOS recreation.
    static let editableCases: [IdentifierField] = [.imei1, .imei2]

    var title: String {
        switch self {
        case .serialNumber:
            return "序列号（SN）"
        case .imei1:
            return "IMEI"
        case .imei2:
            return "IMEI2"
        }
    }

    var placeholder: String {
        switch self {
        case .serialNumber:
            return "输入序列号"
        case .imei1:
            return "输入 15 位 IMEI"
        case .imei2:
            return "输入 15 位 IMEI2"
        }
    }

    var accessibilityIdentifier: String {
        switch self {
        case .serialNumber:
            return "identifier-sn"
        case .imei1:
            return "identifier-imei1"
        case .imei2:
            return "identifier-imei2"
        }
    }
}

enum IdentifierRules {
    static func normalized(_ value: String) -> String {
        value.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func errors(for draft: IdentifierDraft) -> [IdentifierField: String] {
        var errors: [IdentifierField: String] = [:]
        let serialNumber = normalized(draft.serialNumber)
        let imei1 = normalized(draft.imei1)
        let imei2 = normalized(draft.imei2)

        if serialNumber.isEmpty {
            errors[.serialNumber] = "请输入序列号"
        } else if serialNumber.unicodeScalars.count > 32 {
            errors[.serialNumber] = "序列号不能超过 32 位"
        } else if !isAllowedSerialNumber(serialNumber) {
            errors[.serialNumber] = "序列号仅支持字母、数字和连字符"
        }

        if imei1.isEmpty {
            errors[.imei1] = "请输入 IMEI"
        } else if !isFifteenDigits(imei1) {
            errors[.imei1] = "IMEI 必须为 15 位数字"
        }

        if imei2.isEmpty {
            errors[.imei2] = "请输入 IMEI2"
        } else if !isFifteenDigits(imei2) {
            errors[.imei2] = "IMEI2 必须为 15 位数字"
        }

        return errors
    }

    static func validated(_ draft: IdentifierDraft) -> Identifiers? {
        guard errors(for: draft).isEmpty else { return nil }
        return draft.normalized
    }

    private static func isAllowedSerialNumber(_ value: String) -> Bool {
        value.utf8.allSatisfy { byte in
            (byte >= 48 && byte <= 57)
                || (byte >= 65 && byte <= 90)
                || (byte >= 97 && byte <= 122)
                || byte == 45
        }
    }

    private static func isFifteenDigits(_ value: String) -> Bool {
        value.utf8.count == 15 && value.utf8.allSatisfy { $0 >= 48 && $0 <= 57 }
    }
}
