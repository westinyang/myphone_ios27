import SwiftUI

/// Scales the complete control—glass and glyphs—from touch-down so even a
/// short tap gives the same enlarged response as a longer press. No separate
/// border is drawn, which avoids a static inner ring while scaling.
struct PressScaleButtonStyle: ButtonStyle {
    var pressedScale: CGFloat = 1.055

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1)
            .animation(
                .spring(response: 0.18, dampingFraction: 0.62),
                value: configuration.isPressed
            )
    }
}
