import SwiftUI

enum PhoneTheme {
    static let background = Color(uiColor: .systemBackground)
    static let sheetSurface = Color(uiColor: .systemBackground)
    // Values measured from the supplied Display-P3 screenshot and converted to sRGB.
    static let callGreen = Color(
        red: 54.0 / 255.0,
        green: 205.0 / 255.0,
        blue: 93.0 / 255.0
    )
    static let accentBlue = Color(
        red: 0.0,
        green: 130.0 / 255.0,
        blue: 248.0 / 255.0
    )
    static let selectedTabFill = Color.primary.opacity(0.085)
    static let controlRim = Color.primary.opacity(0.10)
    static let fieldSurface = Color(uiColor: .secondarySystemBackground)
    static let destructive = Color(uiColor: .systemRed)
}
