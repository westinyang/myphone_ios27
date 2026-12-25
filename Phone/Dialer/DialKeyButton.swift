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
                .glassEffect(.regular, in: Circle())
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
            if let symbolName = key.symbolName {
                Image(systemName: symbolName)
                    .font(PhoneTypography.keyNumber)
            } else {
                Text(key.rawValue)
                    .font(PhoneTypography.keyNumber)
                    .offset(y: -7.5)
            }

            if let caption = key.caption {
                Text(caption)
                    .font(PhoneTypography.keyCaption)
                    .kerning(PhoneTypography.keyCaptionTracking)
                    .offset(y: 16)
            }
        }
        .foregroundStyle(Color.primary)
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
