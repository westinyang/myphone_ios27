import SwiftUI

struct DialKeyButton: View {
    let key: DialKey
    let diameter: CGFloat
    let onPress: () -> Void
    let onRelease: () -> Void
    let onLongPress: (() -> Void)?

    @State private var isTouching = false
    @State private var pressHandled = false
    @State private var longPressFired = false
    @State private var longPressTask: Task<Void, Never>?
    @State private var resetTask: Task<Void, Never>?

    var body: some View {
        Button {
            // VoiceOver and hardware activations don't go through the drag
            // gesture. Pointer input is handled below at touch-down.
            if !pressHandled {
                onPress()
                onRelease()
            }
        } label: {
            DialKeyFace(key: key)
                .frame(width: diameter, height: diameter)
                .contentShape(Circle())
                .glassEffect(.regular.interactive(), in: Circle())
        }
        .buttonStyle(PressScaleButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in beginPress() }
                .onEnded { _ in endPress() }
        )
        .onDisappear { cancelPress() }
        .accessibilityIdentifier(key.accessibilityIdentifier)
        .accessibilityLabel(key.accessibilityLabel)
    }

    private func beginPress() {
        guard !isTouching else { return }
        isTouching = true
        resetTask?.cancel()
        resetTask = nil
        pressHandled = true
        longPressFired = false
        onPress()

        guard onLongPress != nil else { return }
        longPressTask?.cancel()
        longPressTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(450))
            guard !Task.isCancelled, !longPressFired else { return }
            longPressFired = true
            onLongPress?()
        }
    }

    private func endPress() {
        guard isTouching else { return }
        isTouching = false
        longPressTask?.cancel()
        longPressTask = nil
        onRelease()

        // Let the Button action (which may run just after this callback) see
        // that the touch was already handled, then clear it for the next tap.
        resetTask?.cancel()
        resetTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(20))
            guard !Task.isCancelled else { return }
            pressHandled = false
            resetTask = nil
        }
    }

    private func cancelPress() {
        longPressTask?.cancel()
        longPressTask = nil
        resetTask?.cancel()
        resetTask = nil
        if isTouching {
            isTouching = false
            onRelease()
        }
        pressHandled = false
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
    let onPress: (DialKey) -> Void
    let onRelease: (DialKey) -> Void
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
                                onPress: { onPress(key) },
                                onRelease: { onRelease(key) },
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
