import CoreGraphics
import Vision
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

    func testVisionDecodesBothDemoIMEIs() throws {
        for value in ["000000000000001", "000000000000002", "123456789012345"] {
            let image = try XCTUnwrap(render(value))
            let request = VNDetectBarcodesRequest()
            request.symbologies = [.code128]
            let handler = VNImageRequestHandler(cgImage: image, options: [:])
            try handler.perform([request])

            let payloads = (request.results ?? []).compactMap(\.payloadStringValue)
            XCTAssertTrue(
                payloads.contains(value),
                "Vision did not decode \(value); got \(payloads)"
            )
        }
    }

    private func render(_ value: String) -> CGImage? {
        guard let encoding = Code128.encode(value) else { return nil }
        let scale = 3
        let height = 132
        let width = encoding.totalModules * scale
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ) else {
            return nil
        }

        context.setFillColor(gray: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.setFillColor(gray: 0, alpha: 1)

        for (index, isBar) in encoding.modules.enumerated() where isBar {
            let x = (encoding.quietZoneModules + index) * scale
            context.fill(CGRect(x: x, y: 0, width: scale, height: height))
        }
        return context.makeImage()
    }
}
