import SwiftUI

struct DialerHeader: View {
    let text: String

    var body: some View {
        Group {
            if !text.isEmpty {
                ViewThatFits(in: .horizontal) {
                    numberLine(fontSize: 36)
                    numberLine(fontSize: 30)
                    numberLine(fontSize: 25)
                    numberLine(fontSize: 21)
                    numberLine(fontSize: 17)
                    numberLine(fontSize: 14)
                }
                .padding(.horizontal, 64)
                .padding(.top, 34)
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(text)
                .accessibilityIdentifier("dialer-number")
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 112, alignment: .top)
    }

    /// A centered glyph run. SF Pro Display's proportional digit advances are
    /// 21.83 pt at 36 pt; the reference zeros land about 22.2 pt apart, so the
    /// run uses 0.39 pt tracking. Star uses U+2217; the hash uses the measured
    /// vector glyph. The small pair-specific adjustments align their visible
    /// ink with the target rather than relying on glyph side bearings.
    private func numberLine(fontSize: CGFloat) -> some View {
        HStack(alignment: .center, spacing: fontSize * (PhoneTypography.dialedNumberTracking / 36)) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, character in
                glyph(for: character, fontSize: fontSize)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
        .offset(x: fontSize * (-0.3 / 36))
    }

    @ViewBuilder
    private func glyph(for character: Character, fontSize: CGFloat) -> some View {
        switch character {
        case "*":
            Text("\u{2217}")
                .font(.system(size: fontSize, weight: .regular))
                .padding(.trailing, fontSize * (-0.55 / 36))
                .offset(y: fontSize * (-2.65 / 36))
        case "#":
            NumberSignGlyph(fontSize: fontSize, variant: .title)
        default:
            Text(String(character))
                .font(.system(size: fontSize, weight: .regular))
        }
    }
}
