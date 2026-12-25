import SwiftUI

struct DialerHeader: View {
    let text: String

    var body: some View {
        ZStack(alignment: .top) {
            if !text.isEmpty {
                Text(text)
                    .font(.system(size: 32, weight: .semibold))
                    .foregroundStyle(Color.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 64)
                    .padding(.top, 32)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("dialer-number")
                    .accessibilityLabel(text)
                    .transition(.opacity)
            }

            HStack {
                Spacer()
                Image(systemName: "person.crop.circle.badge.plus")
                    .font(.system(size: 28, weight: .regular))
                    .foregroundStyle(Color.primary)
                    .frame(width: 44, height: 44)
                    .padding(.top, 8)
                    .padding(.trailing, 10)
                    .opacity(text.isEmpty ? 0 : 1)
                    .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 116, alignment: .top)
    }
}

