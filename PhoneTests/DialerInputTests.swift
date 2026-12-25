import XCTest
@testable import MyPhone

final class DialerInputTests: XCTestCase {
    func testIdentifiersCodeTriggersOnlyAfterTheFinalCharacter() {
        var input = DialerInput()

        XCTAssertNil(input.append("*"))
        XCTAssertNil(input.append("#"))
        XCTAssertNil(input.append("0"))
        XCTAssertNil(input.append("6"))
        XCTAssertEqual(input.append("#"), .identifiers)
    }

    func testEditorCodeTriggers() {
        var input = DialerInput()
        var result: SecretCode?

        for character in "*#0000#" {
            result = input.append(String(character))
        }

        XCTAssertEqual(result, .editor)
        XCTAssertEqual(input.text, "*#0000#")
    }

    func testAnExtraCharacterSuppressesRecognition() {
        var input = DialerInput()
        for character in "*#06#" {
            _ = input.append(String(character))
        }

        XCTAssertNil(input.append("1"))
        input.deleteOne()
        XCTAssertEqual(input.text, "*#06#")
        XCTAssertNil(input.append("X"))
        XCTAssertEqual(input.text, "*#06#")
    }

    func testDeletingAndTypingTheLastCharacterAgainRetriggers() {
        var input = DialerInput()
        for character in "*#06#" {
            _ = input.append(String(character))
        }

        input.deleteOne()
        XCTAssertEqual(input.text, "*#06")
        XCTAssertEqual(input.append("#"), .identifiers)
    }

    func testPlusAndDeleteAndClear() {
        var input = DialerInput()
        _ = input.appendPlus()
        _ = input.append("1")
        XCTAssertEqual(input.text, "+1")
        input.deleteOne()
        XCTAssertEqual(input.text, "+")
        input.clear()
        XCTAssertTrue(input.isEmpty)
    }

    func testLengthLimitAndInvalidCharacters() {
        var input = DialerInput()
        for _ in 0..<DialerInput.maxLength {
            _ = input.append("1")
        }
        XCTAssertEqual(input.text.count, DialerInput.maxLength)
        XCTAssertNil(input.append("2"))
        XCTAssertEqual(input.text.count, DialerInput.maxLength)

        var invalid = DialerInput()
        XCTAssertNil(invalid.append("A"))
        XCTAssertNil(invalid.append(" "))
        XCTAssertTrue(invalid.isEmpty)
    }
}
