import XCTest
@testable import MyPhone

final class IdentifierStoreTests: XCTestCase {
    private var directory: URL!
    private var store: IdentifierStore!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("IdentifierStoreTests-\(UUID().uuidString)", isDirectory: true)
        store = IdentifierStore(fileURL: directory.appendingPathComponent("identifiers.json"))
    }

    override func tearDownWithError() throws {
        if let directory, FileManager.default.fileExists(atPath: directory.path) {
            try FileManager.default.removeItem(at: directory)
        }
    }

    func testMissingFileLoadsDemoValues() {
        XCTAssertEqual(store.load(), .demo)
    }

    func testSaveAndReloadRoundTrip() throws {
        let expected = Identifiers(
            serialNumber: "DEMO-SN-EDITED",
            imei1: "123456789012345",
            imei2: "543210987654321"
        )
        try store.save(expected)

        XCTAssertEqual(store.load(), expected)
        XCTAssertTrue(FileManager.default.fileExists(atPath: store.fileURL.path))
    }

    func testCorruptFileFallsBackToDemo() throws {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try Data("not-json".utf8).write(to: store.fileURL)

        XCTAssertEqual(store.load(), .demo)
    }

    func testInvalidValuesAreNotPersisted() {
        var invalid = Identifiers.demo
        invalid.imei1 = "123"

        XCTAssertThrowsError(try store.save(invalid))
        XCTAssertFalse(FileManager.default.fileExists(atPath: store.fileURL.path))
    }

    func testResetRestoresDemoValues() throws {
        try store.save(Identifiers(
            serialNumber: "CUSTOM",
            imei1: "111111111111111",
            imei2: "222222222222222"
        ))
        try store.resetToDemo()
        XCTAssertEqual(store.load(), .demo)
    }
}

