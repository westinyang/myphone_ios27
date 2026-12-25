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
                Circle()
                    .fill(PhoneTheme.callGreen)
                Image(systemName: "phone.fill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30, height: 30)
                    .foregroundStyle(.white)
            }
            .frame(width: DialerMetrics.callDiameter, height: DialerMetrics.callDiameter)
            .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("call-button")
        .accessibilityLabel("呼叫")
        .accessibilityHint(canCall ? "使用系统电话呼叫此号码" : "请输入号码")
    }

    private var contactButton: some View {
        Button(action: {}) {
            Image(systemName: "person.crop.circle.badge.plus")
                .resizable()
                .scaledToFit()
                .frame(width: 26, height: 22)
                .foregroundStyle(Color.primary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("contact-button")
        .accessibilityLabel("添加联系人")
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
                .resizable()
                .scaledToFit()
                .frame(width: 33, height: 24)
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color.primary)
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
