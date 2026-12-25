import Foundation

struct IdentifierStore: Sendable {
    let fileURL: URL

    init(fileURL: URL = IdentifierStore.defaultFileURL) {
        self.fileURL = fileURL
    }

    static var defaultFileURL: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        return base
            .appendingPathComponent("MyPhone", isDirectory: true)
            .appendingPathComponent("identifiers.json", isDirectory: false)
    }

    func load() -> Identifiers {
        guard let data = try? Data(contentsOf: fileURL),
              let payload = try? JSONDecoder().decode(StoredIdentifiers.self, from: data),
              payload.schemaVersion == 1,
              let validated = IdentifierRules.validated(
                  IdentifierDraft(
                      serialNumber: payload.serialNumber,
                      imei1: payload.imei1,
                      imei2: payload.imei2
                  )
              )
        else {
            return .demo
        }
        return validated
    }

    func save(_ identifiers: Identifiers) throws {
        guard IdentifierRules.validated(IdentifierDraft(identifiers: identifiers)) != nil else {
            throw IdentifierStoreError.invalidIdentifiers
        }

        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let payload = StoredIdentifiers(
            schemaVersion: 1,
            serialNumber: identifiers.serialNumber,
            imei1: identifiers.imei1,
            imei2: identifiers.imei2
        )
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(payload)
        try data.write(to: fileURL, options: [.atomic])
    }

    func resetToDemo() throws {
        try save(.demo)
    }
}

enum IdentifierStoreError: Error {
    case invalidIdentifiers
}

private struct StoredIdentifiers: Codable {
    let schemaVersion: Int
    let serialNumber: String
    let imei1: String
    let imei2: String
}

