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
    /// 21.83 pt at 36 pt; the reference has 0.5 pt of extra tracking between
    /// every two characters.  The reference zeros are therefore 22.33 pt
    /// apart. Star uses U+2217; the hash uses the measured vector glyph.
    private func numberLine(fontSize: CGFloat) -> some View {
        HStack(alignment: .center, spacing: fontSize * (PhoneTypography.dialedNumberTracking / 36)) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, character in
                glyph(for: character, fontSize: fontSize)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    @ViewBuilder
    private func glyph(for character: Character, fontSize: CGFloat) -> some View {
        switch character {
        case "*":
            Text("\u{2217}")
                .font(.system(size: fontSize, weight: .regular))
                .offset(y: fontSize * (-2.65 / 36))
        case "#":
            NumberSignGlyph(fontSize: fontSize, variant: .title)
        default:
            Text(String(character))
                .font(.system(size: fontSize, weight: .regular))
        }
    }
}
