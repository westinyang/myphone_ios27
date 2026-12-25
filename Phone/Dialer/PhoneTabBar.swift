import SwiftUI

private enum PhoneTab: String, CaseIterable, Identifiable {
    case calls
    case contacts
    case keypad

    var id: String { rawValue }

    var title: String {
        switch self {
        case .calls: "通话"
        case .contacts: "联系人"
        case .keypad: "拨号键盘"
        }
    }

    var symbol: String {
        switch self {
        case .calls: "clock.fill"
        case .contacts: "person.crop.circle.fill"
        case .keypad: "circle.grid.3x3.fill"
        }
    }

    var iconSize: CGFloat {
        switch self {
        case .keypad: 22.8
        default: 23
        }
    }
}

struct PhoneTabBar: View {
    private let selectedTab: PhoneTab = .keypad

    var body: some View {
        HStack(spacing: DialerMetrics.tabBarSpacing) {
            mainBar
            searchButton
        }
        .frame(height: DialerMetrics.tabBarHeight)
    }

    private var mainBar: some View {
        HStack(spacing: 0) {
            ForEach(PhoneTab.allCases) { tab in
                tabItem(tab)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(.horizontal, DialerMetrics.tabContentInset)
        .padding(.vertical, 4)
        .frame(height: DialerMetrics.tabBarHeight)
        .frame(maxWidth: .infinity)
        .glassEffect(.regular, in: Capsule())
        .overlay {
            Capsule().strokeBorder(PhoneTheme.controlRim, lineWidth: 0.65)
        }
        .shadow(color: .black.opacity(0.06), radius: 12, y: 4)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("phone-tab-bar")
    }

    private var searchButton: some View {
        Image(systemName: "magnifyingglass")
            .font(.system(size: 23.2, weight: .semibold))
            .foregroundStyle(Color.primary)
            .frame(
                width: DialerMetrics.tabBarSearchSize,
                height: DialerMetrics.tabBarSearchSize
            )
            .glassEffect(.regular, in: Circle())
            .overlay {
                Circle().strokeBorder(PhoneTheme.controlRim, lineWidth: 0.65)
            }
            .shadow(color: .black.opacity(0.06), radius: 12, y: 4)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("搜索")
            .accessibilityIdentifier("tab-search")
    }

    private func tabItem(_ tab: PhoneTab) -> some View {
        let isSelected = tab == selectedTab
        return ZStack {
            if isSelected {
                Capsule()
                    .fill(PhoneTheme.selectedTabFill)
                    .padding(.horizontal, -DialerMetrics.selectedTabOverhang)
            }

            VStack(spacing: 2) {
                Image(systemName: tab.symbol)
                    .font(.system(size: tab.iconSize, weight: .semibold))
                    .frame(height: 27)
                Text(tab.title)
                    .font(PhoneTypography.tabLabel)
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
