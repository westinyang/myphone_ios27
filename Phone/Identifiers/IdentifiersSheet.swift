import SwiftUI

struct IdentifiersSheet: View {
    let identifiers: Identifiers

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                closeButton
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            VStack(alignment: .leading, spacing: 2) {
                Text("共享设备标识符")
                    .font(PhoneTypography.sheetTitle)
                    .foregroundStyle(Color.primary)
                Text("你可以通过扫描条形码共享 IMEI。")
                    .font(PhoneTypography.sheetSubtitle)
                    .foregroundStyle(Color.secondary)
            }
            .padding(.horizontal, 38)
            .padding(.top, 36.5)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("identifiers-heading")

            identifierBlock(label: "IMEI", value: identifiers.imei1)
                .padding(.top, 36)

            identifierBlock(label: "IMEI2", value: identifiers.imei2)
                .padding(.top, 34)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        // Extend the drag hit region under the Home indicator. Without this,
        // a swipe that starts in the bottom safe-area strip never reaches the
        // sheet's gesture and the deferred system gesture has nothing to wait on.
        .ignoresSafeArea(.container, edges: .bottom)
        .contentShape(Rectangle())
        .highPriorityGesture(dismissalSwipe)
        .defersSystemGestures(on: .bottom)
        .background(PhoneTheme.sheetSurface.ignoresSafeArea())
        .background(WindowUpwardSwipeDismiss { dismiss() })
        .phoneSheetStyle()
    }

    /// A vertical swipe anywhere on the card dismisses it. Deferring the
    /// system's bottom-edge gesture lets an upward home-bar swipe close this
    /// sheet instead of leaving the app for the Home Screen.
    private var dismissalSwipe: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                let vertical = value.translation.height
                guard abs(vertical) >= 60,
                      abs(vertical) > abs(value.translation.width)
                else {
                    return
                }
                dismiss()
            }
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 22, weight: .regular))
                .foregroundStyle(Color.primary)
                .frame(width: 44, height: 44)
                .contentShape(Circle())
                .glassEffect(.regular.interactive(), in: Circle())
        }
        .buttonStyle(PressScaleButtonStyle())
        .accessibilityIdentifier("identifiers-close")
        .accessibilityLabel("关闭")
    }

    private func identifierBlock(label: String, value: String) -> some View {
        VStack(spacing: 16) {
            Text("\(label) \(value)")
                .font(PhoneTypography.identifierValue)
                .foregroundStyle(Color.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .accessibilityIdentifier("identifiers-\(label.lowercased())-label")

            BarcodeView(value: value)
                .frame(maxWidth: 308)
                .frame(height: 70)
                .accessibilityIdentifier("identifiers-\(label.lowercased())-barcode")
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
    }
}
