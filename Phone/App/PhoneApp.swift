import SwiftUI

@main
@MainActor
struct PhoneApp: App {
    @StateObject private var model = PhoneModel()

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
        }
    }
}
