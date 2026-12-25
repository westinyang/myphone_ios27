import SwiftUI

struct IdentifiersSheet: View {
    let identifiers: Identifiers

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    closeButton
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 21)

                VStack(alignment: .leading, spacing: 2) {
                    Text("共享设备标识符")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Color.primary)
                    Text("你可以通过扫描条形码共享 IMEI。")
                        .font(.system(size: 16, weight: .regular))
                        .foregroundStyle(Color.secondary)
                }
                .padding(.horizontal, 38)
                .padding(.top, 36)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("identifiers-heading")

                identifierBlock(label: "IMEI", value: identifiers.imei1)
                    .padding(.top, 42)

                identifierBlock(label: "IMEI2", value: identifiers.imei2)
                    .padding(.top, 30)
            }
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .scrollIndicators(.hidden)
        .background(PhoneTheme.sheetSurface.ignoresSafeArea())
        .accessibilityIdentifier("identifiers-sheet")
        .phoneSheetStyle()
    }

    private var closeButton: some View {
        Button {
            dismiss()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 19, weight: .regular))
                .foregroundStyle(Color.primary)
                .frame(width: 44, height: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .glassEffect(.regular.interactive(), in: Circle())
        .overlay {
            Circle().strokeBorder(PhoneTheme.controlRim, lineWidth: 0.6)
        }
        .accessibilityIdentifier("identifiers-close")
        .accessibilityLabel("关闭")
    }

    private func identifierBlock(label: String, value: String) -> some View {
        VStack(spacing: 26) {
            Text("\(label) \(value)")
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(Color.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.78)
                .accessibilityIdentifier("identifiers-\(label.lowercased())-label")

            BarcodeView(value: value)
                .frame(maxWidth: 308)
                .frame(height: 44)
                .accessibilityIdentifier("identifiers-\(label.lowercased())-barcode")
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
    }
}

