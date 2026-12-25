import SwiftUI

private enum PhoneTab: String, CaseIterable, Identifiable {
    case favorites
    case recents
    case contacts
    case keypad
    case voicemail

    var id: String { rawValue }

    var title: String {
        switch self {
        case .favorites: "个人收藏"
        case .recents: "最近通话"
        case .contacts: "联系人"
        case .keypad: "拨号键盘"
        case .voicemail: "语音留言"
        }
    }

    var symbol: String {
        switch self {
        case .favorites: "star.fill"
        case .recents: "clock.fill"
        case .contacts: "person.crop.circle.fill"
        case .keypad: "circle.grid.3x3.fill"
        case .voicemail: "voicemail"
        }
    }

    var symbolSize: CGFloat {
        switch self {
        case .favorites: 25
        case .recents: 23
        case .contacts: 25
        case .keypad: 24
        case .voicemail: 22
        }
    }
}

struct PhoneTabBar: View {
    private let selectedTab: PhoneTab = .keypad

    var body: some View {
        HStack(spacing: 0) {
            ForEach(PhoneTab.allCases) { tab in
                tabItem(tab)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(.horizontal, 4)
        .padding(.vertical, 4)
        .frame(height: DialerMetrics.tabBarHeight)
        .glassEffect(.regular, in: Capsule())
        .overlay {
            Capsule().strokeBorder(PhoneTheme.controlRim, lineWidth: 0.65)
        }
        .shadow(color: .black.opacity(0.06), radius: 12, y: 4)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("电话标签栏")
        .accessibilityIdentifier("phone-tab-bar")
    }

    private func tabItem(_ tab: PhoneTab) -> some View {
        let isSelected = tab == selectedTab
        return ZStack {
            if isSelected {
                Capsule()
                    .fill(PhoneTheme.selectedTabFill)
                    .padding(.horizontal, 1)
            }

            VStack(spacing: 2) {
                Image(systemName: tab.symbol)
                    .font(.system(size: tab.symbolSize, weight: .semibold))
                    .frame(height: 27)
                Text(tab.title)
                    .font(.system(size: 10.5, weight: .semibold))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(isSelected ? PhoneTheme.accentBlue : Color.primary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("tab-\(tab.rawValue)")
    }
}
