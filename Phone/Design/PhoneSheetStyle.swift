import SwiftUI

extension View {
    func phoneSheetStyle() -> some View {
        self
            .presentationDetents([.large])
            .presentationDragIndicator(.hidden)
            .presentationCornerRadius(50)
            .presentationBackground(PhoneTheme.sheetSurface)
    }
}

