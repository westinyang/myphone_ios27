import SwiftUI

/// A fast tap must visibly inflate immediately, but a long hold should settle
/// to the native interactive-glass size instead of stacking an extra permanent
/// scale on top of it. The transient boost gives the quick "inflate and settle"
/// response; after 90 ms it returns to 1 and lets the system glass drive the
/// sustained press and drag deformation.
struct PressScaleButtonStyle: ButtonStyle {
    var quickBoost: CGFloat = 1.08

    func makeBody(configuration: Configuration) -> some View {
        PressScaleContent(configuration: configuration, quickBoost: quickBoost)
    }
}

private struct PressScaleContent: View {
    let configuration: ButtonStyle.Configuration
    let quickBoost: CGFloat

    @State private var boost: CGFloat = 1

    var body: some View {
        configuration.label
            .scaleEffect(boost)
            .onChange(of: configuration.isPressed) { _, isPressed in
                if isPressed {
                    withAnimation(.spring(response: 0.09, dampingFraction: 0.62)) {
                        boost = quickBoost
                    }
                } else {
                    withAnimation(.spring(response: 0.24, dampingFraction: 0.7)) {
                        boost = 1
                    }
                }
            }
            .task(id: configuration.isPressed) {
                guard configuration.isPressed else { return }
                try? await Task.sleep(for: .milliseconds(90))
                guard !Task.isCancelled else { return }
                withAnimation(.spring(response: 0.2, dampingFraction: 0.78)) {
                    boost = 1
                }
            }
    }
}
