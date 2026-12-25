import XCTest
@testable import MyPhone

final class IdentifierRulesTests: XCTestCase {
    func testDemoValuesAreValid() {
        let draft = IdentifierDraft(identifiers: .demo)
        XCTAssertTrue(IdentifierRules.errors(for: draft).isEmpty)
        XCTAssertEqual(IdentifierRules.validated(draft), .demo)
    }

    func testEmptyAndInvalidSerialNumber() {
        var draft = IdentifierDraft(identifiers: .demo)
        draft.serialNumber = "   "
        XCTAssertEqual(IdentifierRules.errors(for: draft)[.serialNumber], "请输入序列号")

        draft.serialNumber = String(repeating: "A", count: 33)
        XCTAssertEqual(IdentifierRules.errors(for: draft)[.serialNumber], "序列号不能超过 32 位")

        draft.serialNumber = "SN 123"
        XCTAssertEqual(IdentifierRules.errors(for: draft)[.serialNumber], "序列号仅支持字母、数字和连字符")
    }

    func testSerialNumberIsTrimmedAndAllowsLowercase() {
        var draft = IdentifierDraft(identifiers: .demo)
        draft.serialNumber = "  demo-sn-9  "
        let validated = IdentifierRules.validated(draft)
        XCTAssertEqual(validated?.serialNumber, "demo-sn-9")
    }

    func testIMEIMustBeFifteenDigits() {
        var draft = IdentifierDraft(identifiers: .demo)
        draft.imei1 = "123"
        XCTAssertEqual(IdentifierRules.errors(for: draft)[.imei1], "IMEI 必须为 15 位数字")

        draft.imei1 = "1234567890123456"
        XCTAssertNotNil(IdentifierRules.errors(for: draft)[.imei1])

        draft.imei1 = "12345678901234A"
        XCTAssertEqual(IdentifierRules.errors(for: draft)[.imei1], "IMEI 必须为 15 位数字")

        draft.imei1 = "123456789012345"
        XCTAssertNil(IdentifierRules.errors(for: draft)[.imei1])
    }

    func testSecondIMEIHasItsOwnError() {
        var draft = IdentifierDraft(identifiers: .demo)
        draft.imei2 = ""
        XCTAssertEqual(IdentifierRules.errors(for: draft)[.imei2], "请输入 IMEI2")
        XCTAssertNil(IdentifierRules.errors(for: draft)[.imei1])
    }
}
