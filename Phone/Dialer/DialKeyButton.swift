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
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: Circle())
        .overlay {
            Circle().strokeBorder(PhoneTheme.keyRim, lineWidth: 0.55)
        }
        .shadow(color: .black.opacity(0.035), radius: 8, y: 3)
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
        VStack(spacing: -2) {
            Text(key.rawValue)
                .font(.system(size: 31, weight: .regular))
                .frame(height: 35)
            if let caption = key.caption {
                Text(caption)
                    .font(.system(size: 9.5, weight: .semibold))
                    .kerning(1.15)
                    .frame(height: 11, alignment: .top)
            }
        }
        .foregroundStyle(Color.primary)
        .offset(y: key.caption == nil ? 0 : -1)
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

