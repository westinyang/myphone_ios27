import XCTest
@testable import MyPhone

final class DialerMetricsTests: XCTestCase {
    func testReferenceKeyGeometry() {
        XCTAssertEqual(DialerMetrics.keyDiameter(availableWidth: 440), 88)
        XCTAssertEqual(DialerMetrics.keypadHeight(keyDiameter: 88), 412)
        XCTAssertEqual(
            DialerMetrics.fixedDialerContentHeight(keyDiameter: 88),
            526.68,
            accuracy: 0.001
        )
        XCTAssertEqual(DialerMetrics.referenceTopGap, 206.0)
    }

    func testKeyGeometryAndLayoutFitSupportedWidths() {
        for width in [430, 440] {
            let diameter = DialerMetrics.keyDiameter(availableWidth: CGFloat(width))
            let keypadWidth = 3 * diameter + 2 * DialerMetrics.keyHorizontalGap
            XCTAssertGreaterThanOrEqual(diameter, 44)
            XCTAssertLessThanOrEqual(keypadWidth, CGFloat(width))
        }
    }

    func testReferenceLayoutMatchesTheMeasuredTargetDevice() {
        // iPhone 17 Pro Max: 62 pt top inset, 34 pt bottom inset.
        let keypadTop = 62 + DialerMetrics.referenceTopGap
        let callCenter = keypadTop
            + DialerMetrics.keypadHeight(keyDiameter: 88)
            + DialerMetrics.keypadToCallGap
            + DialerMetrics.callDiameter / 2

        XCTAssertEqual(keypadTop, 268.0, accuracy: 0.001)
        XCTAssertEqual(callCenter, 750.015, accuracy: 0.001)
        XCTAssertEqual(956 - DialerMetrics.tabBarBottomMargin - DialerMetrics.tabBarHeight, 873)
        XCTAssertEqual(
            440 - 2 * DialerMetrics.tabBarHorizontalMargin
                - DialerMetrics.tabBarSpacing - DialerMetrics.tabBarSearchSize,
            328
        )
    }
}
