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

    /// A centered glyph run. On the CI runtime SF Pro's 36 pt digits advance
    /// about 22.3 pt; the reference zeros are about 22.2 pt apart, so the run
    /// uses -0.05 pt tracking. Star uses U+2217; the hash uses the measured
    /// vector glyph. The small pair-specific paddings align their visible ink
    /// with the target instead of relying on glyph side bearings.
    private func numberLine(fontSize: CGFloat) -> some View {
        HStack(alignment: .center, spacing: fontSize * (PhoneTypography.dialedNumberTracking / 36)) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, character in
                glyph(for: character, fontSize: fontSize)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
        .offset(x: fontSize * (-0.125 / 36))
    }

    @ViewBuilder
    private func glyph(for character: Character, fontSize: CGFloat) -> some View {
        switch character {
        case "*":
            Text("\u{2217}")
                .font(.system(size: fontSize, weight: .regular))
                .padding(.trailing, fontSize * (-0.11 / 36))
                .offset(y: fontSize * (-2.65 / 36))
        case "#":
            NumberSignGlyph(fontSize: fontSize, variant: .title)
                .padding(.trailing, fontSize * (0.77 / 36))
        default:
            Text(String(character))
                .font(.system(size: fontSize, weight: .regular))
                .offset(y: fontSize * (-0.33 / 36))
        }
    }
}
