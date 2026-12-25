import SwiftUI

struct DialKeyButton: View {
    let key: DialKey
    let diameter: CGFloat
    let onTap: () -> Void
    let onLongPress: (() -> Void)?

    @State private var longPressHandled = false

    var body: some View {
        Button {
            if longPressHandled {
                longPressHandled = false
                return
            }
            onTap()
        } label: {
            DialKeyFace(key: key)
                .frame(width: diameter, height: diameter)
                .contentShape(Circle())
                .glassEffect(.regular.interactive(), in: Circle())
        }
        .buttonStyle(PressScaleButtonStyle())
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.45)
                .onEnded { _ in
                    guard let onLongPress else { return }
                    longPressHandled = true
                    onLongPress()
                }
        )
        .accessibilityIdentifier(key.accessibilityIdentifier)
        .accessibilityLabel(key.accessibilityLabel)
    }
}

private struct DialKeyFace: View {
    let key: DialKey

    var body: some View {
        ZStack {
            switch key {
            case .star:
                // U+2217, not the smaller ASCII asterisk and not the oversized
                // SF Symbols asterisk. The glyph's ink is centered on the key.
                Text("\u{2217}")
                    .font(PhoneTypography.keyNumber)
                    .offset(y: -2.51)
            case .hash:
                NumberSignGlyph(fontSize: 40, variant: .key)
                    .offset(y: 0.167)
            default:
                Text(key.rawValue)
                    .font(PhoneTypography.keyNumber)
                    .offset(y: -8.1)
            }

            if let caption = key.caption {
                if key == .zero {
                    Text(caption)
                        .font(.system(size: 16.6, weight: .bold))
                        .offset(y: 14.5)
                } else {
                    CaptionLine(text: caption)
                        .offset(y: 16)
                }
            }
        }
        .foregroundStyle(Color.primary)
        .accessibilityHidden(true)
    }
}

/// Explicit inter-character spacing keeps the group centered on the digit.
/// `Text.kerning` also appends trailing space after the last character,
/// which shifted ABC / DEF / TUV etc. about 1.5 pt to the left.
private struct CaptionLine: View {
    let text: String

    var body: some View {
        HStack(spacing: PhoneTypography.keyCaptionTracking) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, character in
                Text(String(character))
                    .font(PhoneTypography.keyCaption)
            }
        }
        .accessibilityHidden(true)
    }
}

struct DialKeypad: View {
    let onTap: (DialKey) -> Void
    let onLongPressZero: () -> Void

    var body: some View {
        GeometryReader { proxy in
            let diameter = DialerMetrics.keyDiameter(availableWidth: proxy.size.width)

            VStack(spacing: DialerMetrics.keyRowGap) {
                ForEach(DialKey.rows, id: \.self) { row in
                    HStack(spacing: DialerMetrics.keyHorizontalGap) {
                        ForEach(row) { key in
                            DialKeyButton(
                                key: key,
                                diameter: diameter,
                                onTap: { onTap(key) },
                                onLongPress: key == .zero ? onLongPressZero : nil
                            )
                        }
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .top)
        }
    }
}
