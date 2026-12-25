import SwiftUI

struct DialerHeader: View {
    let text: String

    var body: some View {
        Group {
            if !text.isEmpty {
                styledText
                    .font(PhoneTypography.dialedNumber)
                    .foregroundStyle(Color.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.55)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 64)
                    .padding(.top, 34)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel(text)
                    .accessibilityIdentifier("dialer-number")
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 112, alignment: .top)
    }

    private var styledText: Text {
        text.reduce(Text("")) { result, character in
            switch character {
            case "*":
                return result + Text(Image(systemName: "asterisk"))
            case "#":
                return result + Text(Image(systemName: "number"))
            default:
                return result + Text(String(character))
            }
        }
    }
}
