import XCTest
@testable import MyPhone

final class DialerMetricsTests: XCTestCase {
    func testReferenceKeyGeometry() {
        XCTAssertEqual(DialerMetrics.keyDiameter(availableWidth: 430), 88)
        XCTAssertEqual(DialerMetrics.keypadHeight(keyDiameter: 88), 412)
        XCTAssertEqual(
            DialerMetrics.fixedDialerHeight(keyDiameter: 88),
            633
        )
    }

    func testKeyGeometryAndLayoutFitSupportedWidths() {
        for width in [320, 375, 393, 430, 440] {
            let diameter = DialerMetrics.keyDiameter(availableWidth: CGFloat(width))
            let keypadWidth = 3 * diameter + 2 * DialerMetrics.keyHorizontalGap
            XCTAssertGreaterThanOrEqual(diameter, 44)
            XCTAssertLessThanOrEqual(keypadWidth, CGFloat(width))
        }
    }

    func testFixedContentFitsTheKnownShortPhoneSafeArea() {
        // iPhone SE-class safe area and the shortest current Home Button layout.
        XCTAssertLessThanOrEqual(DialerMetrics.fixedDialerHeight(keyDiameter: 88), 647)
    }
}
