import XCTest
@testable import MyPhone

final class Code128Tests: XCTestCase {
    func testFifteenDigitsUseCompactEncodingWithExpectedModuleCount() {
        let encoding = Code128.encode("000000000000001")

        XCTAssertEqual(encoding?.modules.count, 134)
        XCTAssertEqual(encoding?.quietZoneModules, 10)
        XCTAssertEqual(encoding?.totalModules, 154)
        let modules = try! XCTUnwrap(encoding?.modules)
        XCTAssertEqual(modules.first, true)
        XCTAssertEqual(modules.last, true)
    }

    func testDifferentValuesProduceDifferentSymbols() {
        XCTAssertNotEqual(
            Code128.encode("000000000000001")?.modules,
            Code128.encode("000000000000002")?.modules
        )
    }

    func testEvenDigitsStayInSubsetC() {
        let encoding = Code128.encode("12345678")
        // Start C, four data symbols, checksum, and the 13-module stop symbol.
        XCTAssertEqual(encoding?.modules.count, 11 * 6 + 13)
    }

    func testUnsupportedInputIsRejected() {
        XCTAssertNil(Code128.encode(""))
        XCTAssertNil(Code128.encode("123\n456"))
        XCTAssertNil(Code128.encode("中文"))
    }

    func testKnownFixturesMatchIndependentCode128Reference() {
        // These bit strings were independently decoded as Code 128 by zxing-cpp.
        // Vision's barcode detector cannot create an inference context in the
        // iOS Simulator, so the CI oracle is an exact module fixture instead.
        let first = "11010011100110110011001101100110011011001100110110011001101100110011011001100110110011001011110111010011100110111001101001100011101011"
        let second = "11010011100110110011001101100110011011001100110110011001101100110011011001100110110011001011110111011001110010100011010001100011101011"

        XCTAssertEqual(bits("000000000000001"), first)
        XCTAssertEqual(bits("000000000000002"), second)
    }

    private func bits(_ value: String) -> String? {
        Code128.encode(value)?.modules.map { $0 ? "1" : "0" }.joined()
    }
}
