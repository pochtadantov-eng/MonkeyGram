import SwiftUI

struct RootTabView: View {
    @State private var selection = 2

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack { ContactsView() }
                .tabItem { Label("Контакты", systemImage: "person.2.fill") }
                .tag(0)

            NavigationStack { WalletView() }
                .tabItem { Label("Кошелёк", systemImage: "wallet.pass.fill") }
                .tag(1)

            NavigationStack { ChatsListView() }
                .tabItem { Label("Чаты", systemImage: "message.fill") }
                .tag(2)

            NavigationStack { MonkeyGramTabView() }
                .tabItem { Label("MonkeyGram", systemImage: "sparkles") }
                .tag(3)

            NavigationStack { SettingsView() }
                .tabItem { Label("Настройки", systemImage: "gearshape.fill") }
                .tag(4)
        }
    }
}
