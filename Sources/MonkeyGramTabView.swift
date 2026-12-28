import SwiftUI

struct MonkeyGramTabView: View {
    @EnvironmentObject var store: Store
    @State private var starsText = ""
    @State private var tonText = ""
    @State private var gramText = ""
    @State private var confirmReset = false

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("🐒").font(.system(size: 44))
                        VStack(alignment: .leading) {
                            Text("MonkeyGram").font(.largeTitle.bold())
                            Text("Визуальная экономика").font(.subheadline).foregroundStyle(.secondary)
                        }
                    }
                }
                .listRowBackground(Color.clear)
            }

            Section("Текущие балансы") {
                balanceRow(symbol: "⭐", title: "Stars", value: Fmt.int(store.wallet.stars), tint: TG.stars)
                balanceRow(symbol: "💎", title: "TON",   value: Fmt.dec(store.wallet.ton),   tint: TG.ton)
                balanceRow(symbol: "G",  title: "Gram",  value: Fmt.int(store.wallet.gram),  tint: TG.gram)
            }

            Section("Установить визуальный баланс") {
                HStack {
                    Text("⭐").frame(width: 24)
                    TextField(Fmt.int(store.wallet.stars), text: $starsText)
                        .keyboardType(.numberPad)
                    Button("Set") { commit(.stars) }.buttonStyle(.borderless)
                }
                HStack {
                    Text("💎").frame(width: 24)
                    TextField(Fmt.dec(store.wallet.ton), text: $tonText)
                        .keyboardType(.decimalPad)
                    Button("Set") { commit(.ton) }.buttonStyle(.borderless)
                }
                HStack {
                    Text("G").frame(width: 24)
                    TextField(Fmt.int(store.wallet.gram), text: $gramText)
                        .keyboardType(.numberPad)
                    Button("Set") { commit(.gram) }.buttonStyle(.borderless)
                }
            }

            Section("Быстрые пресеты") {
                presetRow("Богатый кит",    stars: 1_000_000, ton: 500,  gram: 250_000)
                presetRow("Умеренно",       stars: 100_000,   ton: 75,   gram: 50_000)
                presetRow("Эконом",         stars: 10_000,    ton: 10,   gram: 5_000)
                presetRow("Полный ноль",    stars: 0,         ton: 0,    gram: 0)
            }

            Section {
                Button(role: .destructive) { confirmReset = true } label: {
                    Label("Сбросить всё", systemImage: "arrow.counterclockwise")
                }
            }

            Section {
                Text("Все балансы, подарки, переводы и сообщения живут только на этом устройстве. Настоящие Telegram-балансы не меняются.")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("MonkeyGram")
        .alert("Сбросить состояние?", isPresented: $confirmReset) {
            Button("Отмена", role: .cancel) {}
            Button("Сбросить", role: .destructive) { store.reset() }
        }
    }

    private func balanceRow(symbol: String, title: String, value: String, tint: Color) -> some View {
        HStack {
            Text(symbol).font(.title3).frame(width: 32)
            Text(title)
            Spacer()
            Text(value).monospacedDigit().foregroundStyle(tint).font(.body.weight(.semibold))
        }
    }

    private func presetRow(_ title: String, stars: Int64, ton: Double, gram: Int64) -> some View {
        Button {
            store.setStars(stars)
            store.setTon(ton)
            store.setGram(gram)
        } label: {
            HStack {
                Text(title)
                Spacer()
                Text("⭐\(Fmt.int(stars))  💎\(Fmt.dec(ton))  G\(Fmt.int(gram))")
                    .font(.caption).foregroundStyle(.secondary)
            }
        }
    }

    private func commit(_ c: Currency) {
        switch c {
        case .stars:
            if let v = Int64(starsText) { store.setStars(v); starsText = "" }
        case .ton:
            if let v = Double(tonText.replacingOccurrences(of: ",", with: ".")) { store.setTon(v); tonText = "" }
        case .gram:
            if let v = Int64(gramText) { store.setGram(v); gramText = "" }
        }
    }
}
