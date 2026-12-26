import SwiftUI

struct CallControls: View {
    let canDelete: Bool
    let onCall: () -> Void
    let onDelete: () -> Void

    var body: some View {
        ZStack {
            callButton

            if canDelete {
                HStack {
                    contactButton
                    Spacer()
                    deleteButton
                }
                .padding(.leading, DialerMetrics.contactLeadingInset)
                .padding(.trailing, DialerMetrics.deleteTrailingInset)
                .transition(.opacity.combined(with: .scale(scale: 0.88)))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: DialerMetrics.callDiameter)
    }

    private var callButton: some View {
        Button(action: onCall) {
            ZStack {
                Image(systemName: "phone.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 30)
                    .foregroundStyle(.white)
            }
            .frame(width: DialerMetrics.callDiameter, height: DialerMetrics.callDiameter)
            .contentShape(Circle())
            .glassEffect(
                .regular.tint(PhoneTheme.callGreen).interactive(),
                in: Circle()
            )
        }
        .buttonStyle(PressScaleButtonStyle())
        .accessibilityIdentifier("call-button")
        .accessibilityLabel("呼叫")
        .accessibilityHint("此演示不执行呼叫")
    }

    private var contactButton: some View {
        Button(action: {}) {
            Image(systemName: "person.crop.circle.badge.plus")
                .resizable()
                .frame(width: 27.5, height: 23.76)
                .foregroundStyle(Color.primary)
                .offset(x: -0.74, y: 0.9)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("contact-button")
        .accessibilityLabel("添加联系人")
    }

    private var deleteButton: some View {
        DeleteKeyButton(onDelete: onDelete)
    }
}

private struct DeleteKeyButton: View {
    let onDelete: () -> Void

    @State private var repeatTask: Task<Void, Never>?
    @State private var repeated = false

    var body: some View {
        Button {
            if repeated {
                repeated = false
            } else {
                onDelete()
            }
        } label: {
            ZStack {
                // The reference tag is wider than this runtime's symbol while
                // its × stays at the original scale, so render the two layers
                // separately: stretched tag underneath, original × on top.
                Image(systemName: "delete.left.fill")
                    .resizable()
                    .frame(width: 33, height: 24)
                    .symbolRenderingMode(.palette)
                    // Both symbol layers must be opaque before the whole icon
                    // gets its 10.2% alpha. Applying alpha to each palette
                    // layer separately made their overlap twice as dark and
                    // produced a ghost/shadow around the black X.
                    .foregroundStyle(Color.primary, Color.primary)
                    .opacity(0.102)
                    .offset(x: -0.17, y: 0.65)
                Image(systemName: "delete.left.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 33, height: 24)
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Color.primary, Color.clear)
                    .offset(x: 1.33, y: 0.5)
            }
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in beginHolding() }
                .onEnded { _ in endHolding() }
        )
        .accessibilityIdentifier("delete-button")
        .accessibilityLabel("删除")
        .accessibilityHint("点按删除一位，长按快速连续删除")
        .onDisappear { endHolding() }
    }

    private func beginHolding() {
        guard repeatTask == nil else { return }
        repeated = false
        repeatTask = Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(200))
            guard !Task.isCancelled else { return }
            repeated = true
            while !Task.isCancelled {
                onDelete()
                try? await Task.sleep(for: .milliseconds(45))
            }
        }
    }

    private func endHolding() {
        repeatTask?.cancel()
        repeatTask = nil
    }
}
