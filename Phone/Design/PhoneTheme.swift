import SwiftUI

enum PhoneTheme {
    static let background = Color(uiColor: .systemBackground)
    static let sheetSurface = Color(uiColor: .systemBackground)
    static let callGreen = Color(
        red: 104.0 / 255.0,
        green: 202.0 / 255.0,
        blue: 106.0 / 255.0
    )
    static let accentBlue = Color(
        red: 56.0 / 255.0,
        green: 128.0 / 255.0,
        blue: 239.0 / 255.0
    )
    static let selectedTabFill = Color(uiColor: .secondarySystemFill)
    static let keyRim = Color.primary.opacity(0.14)
    static let controlRim = Color.primary.opacity(0.10)
    static let fieldSurface = Color(uiColor: .secondarySystemBackground)
    static let destructive = Color(uiColor: .systemRed)
}
