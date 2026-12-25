import CoreGraphics

enum DialerMetrics {
    static let referenceSize = CGSize(width: 430, height: 932)

    static let keyDiameterMaximum: CGFloat = 88
    static let minimumSideMargin: CGFloat = 12
    static let keyHorizontalGap: CGFloat = 24
    static let keyRowGap: CGFloat = 20
    static let callDiameter: CGFloat = 89
    static let keypadToCallGap: CGFloat = 25
    static let bottomReserve: CGFloat = 107
    static let tabBarHeight: CGFloat = 63
    static let tabBarHorizontalMargin: CGFloat = 20
    static let tabBarBottomMargin: CGFloat = 20
    static let deleteTrailingInset: CGFloat = 84

    static func keyDiameter(availableWidth: CGFloat) -> CGFloat {
        let candidate = (availableWidth - 2 * minimumSideMargin - 2 * keyHorizontalGap) / 3
        return max(44, min(keyDiameterMaximum, candidate))
    }

    static func keypadHeight(keyDiameter: CGFloat) -> CGFloat {
        4 * keyDiameter + 3 * keyRowGap
    }

    static func fixedDialerHeight(keyDiameter: CGFloat) -> CGFloat {
        keypadHeight(keyDiameter: keyDiameter)
            + keypadToCallGap
            + callDiameter
            + bottomReserve
    }
}
