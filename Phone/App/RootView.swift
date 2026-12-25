import SwiftUI

struct RootView: View {
    @ObservedObject var model: PhoneModel

    var body: some View {
        ZStack {
            PhoneTheme.background.ignoresSafeArea()
            DialerView(model: model)
        }
        .sheet(item: $model.activeSheet) { sheet in
            switch sheet {
            case .identifiers:
                IdentifiersSheet(identifiers: model.identifiers)
            case .editor:
                IdentifierEditorSheet(initial: model.identifiers) { identifiers in
                    try model.saveIdentifiers(identifiers)
                }
            }
        }
        .defersSystemGestures(
            on: model.activeSheet == nil ? Edge.Set() : .bottom
        )
        .task { @MainActor in
            KeyTonePlayer.shared.prepare()
        }
    }
}
