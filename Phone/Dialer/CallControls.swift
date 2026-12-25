import SwiftUI

struct CallControls: View {
    let canDelete: Bool
    let canCall: Bool
    let onCall: () -> Void
    let onDelete: () -> Void
    let onDeleteLongPress: () -> Void

    var body: some View {
        ZStack {
            callButton

            if canDelete {
                HStack {
                    Spacer()
                    deleteButton
                }
                .padding(.trailing, DialerMetrics.deleteTrailingInset)
                .transition(.opacity.combined(with: .scale(scale: 0.88)))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: DialerMetrics.callDiameter)
    }

    private var callButton: some View {
        Button(action: onCall) {
            Image(systemName: "phone.fill")
                .font(.system(size: 31, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: DialerMetrics.callDiameter, height: DialerMetrics.callDiameter)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.tint(PhoneTheme.callGreen).interactive(), in: Circle())
        .overlay {
            Circle().strokeBorder(Color.white.opacity(0.22), lineWidth: 0.8)
        }
        .shadow(color: PhoneTheme.callGreen.opacity(0.20), radius: 10, y: 5)
        .accessibilityIdentifier("call-button")
        .accessibilityLabel("呼叫")
        .accessibilityHint(canCall ? "使用系统电话呼叫此号码" : "请输入号码")
    }

    private var deleteButton: some View {
        DeleteKeyButton(onTap: onDelete, onLongPress: onDeleteLongPress)
    }
}

private struct DeleteKeyButton: View {
    let onTap: () -> Void
    let onLongPress: () -> Void

    @State private var longPressHandled = false

    var body: some View {
        Button {
            if longPressHandled {
                longPressHandled = false
                return
            }
            onTap()
        } label: {
            Image(systemName: "delete.left.fill")
                .font(.system(size: 31, weight: .regular))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color(uiColor: .systemGray2))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.45)
                .onEnded { _ in
                    longPressHandled = true
                    onLongPress()
                }
        )
        .accessibilityIdentifier("delete-button")
        .accessibilityLabel("删除")
        .accessibilityHint("点按删除一位，长按清空")
    }
}

