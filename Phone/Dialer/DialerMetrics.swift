import CoreGraphics

enum DialerMetrics {
    static let referenceSize = CGSize(width: 440, height: 956)

    static let referenceTopGap: CGFloat = 205.7
    static let keyDiameterMaximum: CGFloat = 88
    static let minimumSideMargin: CGFloat = 12
    static let keyHorizontalGap: CGFloat = 24
    static let keyRowGap: CGFloat = 20
    static let callDiameter: CGFloat = 89.33
    static let keypadToCallGap: CGFloat = 25.65
    static let tabBarHeight: CGFloat = 63
    static let tabBarHorizontalMargin: CGFloat = 20
    static let tabBarBottomMargin: CGFloat = 21
    static let tabBarSearchSize: CGFloat = 63
    static let tabBarSpacing: CGFloat = 7
    static let tabContentInset: CGFloat = 10
    static let selectedTabOverhang: CGFloat = 5
    static let contactLeadingInset: CGFloat = 84
    static let deleteTrailingInset: CGFloat = 88

    static func keyDiameter(availableWidth: CGFloat) -> CGFloat {
        let candidate = (availableWidth - 2 * minimumSideMargin - 2 * keyHorizontalGap) / 3
        return max(44, min(keyDiameterMaximum, candidate))
    }

    static func keypadHeight(keyDiameter: CGFloat) -> CGFloat {
        4 * keyDiameter + 3 * keyRowGap
    }

    static func fixedDialerContentHeight(keyDiameter: CGFloat) -> CGFloat {
        keypadHeight(keyDiameter: keyDiameter)
            + keypadToCallGap
            + callDiameter
    }
}
