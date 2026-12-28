import SwiftUI

@main
struct MonkeyGramApp: App {
    @StateObject private var store = Store.shared

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .preferredColorScheme(nil)
                .tint(TG.accent)
        }
    }
}
