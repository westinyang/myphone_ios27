import XCTest
@testable import MyPhone

final class PhoneModelTests: XCTestCase {
    private var directory: URL!
    private var store: IdentifierStore!

    override func setUpWithError() throws {
        directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("PhoneModelTests-\(UUID().uuidString)", isDirectory: true)
        store = IdentifierStore(fileURL: directory.appendingPathComponent("identifiers.json"))
    }

    override func tearDownWithError() throws {
        if let directory, FileManager.default.fileExists(atPath: directory.path) {
            try FileManager.default.removeItem(at: directory)
        }
    }

    @MainActor
    func testSecretCodePresentsOneShotSheetAndEditingCanRetrigger() {
        let model = PhoneModel(store: store)

        for character in "*#06" {
            model.append(String(character))
            XCTAssertNil(model.activeSheet)
        }
        model.append("#")
        XCTAssertEqual(model.activeSheet?.id, "identifiers")
        XCTAssertEqual(model.inputText, "")
        XCTAssertNil(model.dialURL)

        model.activeSheet = nil
        XCTAssertNil(model.activeSheet)
        XCTAssertEqual(model.inputText, "")

        for character in "*#06#" {
            model.append(String(character))
        }
        XCTAssertEqual(model.activeSheet?.id, "identifiers")
        XCTAssertEqual(model.inputText, "")
    }

    @MainActor
    func testEditorCodeAndSaveUpdateTheModelAndStore() throws {
        let model = PhoneModel(store: store)
        for character in "*#0000#" {
            model.append(String(character))
        }
        XCTAssertEqual(model.activeSheet?.id, "editor")
        XCTAssertEqual(model.inputText, "")

        let changed = Identifiers(
            serialNumber: "DEMO-SN-CHANGED",
            imei1: "123456789012345",
            imei2: "543210987654321"
        )
        try model.saveIdentifiers(changed)
        XCTAssertEqual(model.identifiers, changed)
        XCTAssertEqual(store.load(), changed)
    }

    @MainActor
    func testNormalNumberCanBeHandedToTheSystemDialer() {
        let model = PhoneModel(store: store)
        for character in "123" {
            model.append(String(character))
        }
        XCTAssertEqual(model.inputText, "123")
        XCTAssertEqual(model.dialURL?.absoluteString, "tel:123")
        XCTAssertTrue(model.canCall)
    }

    @MainActor
    func testLongPressZeroReplacesTheTrailingZeroWithPlus() {
        let model = PhoneModel(store: store)
        for character in "12" {
            model.append(String(character))
        }
        model.append("0")
        XCTAssertEqual(model.inputText, "120")
        model.replaceTrailingZeroWithPlus()
        XCTAssertEqual(model.inputText, "12+")
    }
}
