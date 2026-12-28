import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        List {
            Section {
                HStack(spacing: 14) {
                    Circle().fill(TG.accent).frame(width: 72, height: 72)
                        .overlay(Text("Я").font(.title.bold()).foregroundStyle(.white))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Вы").font(.title3.weight(.semibold))
                        Text("@monkeygram_user").font(.subheadline).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
                .padding(.vertical, 6)
            }

            Section("Мой кошелёк") {
                NavigationLink {
                    StarsBalanceView()
                } label: {
                    Label("Stars", systemImage: "star.fill").foregroundStyle(TG.stars)
                    Spacer()
                    Text(Fmt.int(store.wallet.stars)).foregroundStyle(.secondary).monospacedDigit()
                }
                NavigationLink {
                    TonBalanceView()
                } label: {
                    Label("TON", systemImage: "diamond.fill").foregroundStyle(TG.ton)
                    Spacer()
                    Text(Fmt.dec(store.wallet.ton)).foregroundStyle(.secondary).monospacedDigit()
                }
                NavigationLink {
                    WalletView()
                } label: {
                    Label("Gram", systemImage: "banknote.fill").foregroundStyle(TG.gram)
                    Spacer()
                    Text(Fmt.int(store.wallet.gram)).foregroundStyle(.secondary).monospacedDigit()
                }
            }

            Section("Приложение") {
                Label("Уведомления", systemImage: "bell.fill")
                Label("Конфиденциальность", systemImage: "lock.fill")
                Label("Хранилище", systemImage: "internaldrive.fill")
                Label("Оформление", systemImage: "paintpalette.fill")
                Label("Язык", systemImage: "character.book.closed.fill")
            }

            Section {
                HStack {
                    Spacer()
                    VStack(spacing: 4) {
                        Text("MonkeyGram").font(.caption).foregroundStyle(.secondary)
                        Text("1.0.0 · visual-only mod").font(.caption2).foregroundStyle(.secondary)
                    }
                    Spacer()
                }
            }
            .listRowBackground(Color.clear)
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Настройки")
    }
}
