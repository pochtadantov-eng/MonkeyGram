import SwiftUI

@available(iOS 16.0, *)
struct MonkeyGramTabView: View {
    var body: some View {
        List {
            NavigationLink {
                MonkeyGramBalancesView()
            } label: {
                Label("Балансы", systemImage: "wallet.pass")
            }
            NavigationLink {
                MonkeyGramOptionsView()
            } label: {
                Label("Прочее", systemImage: "slider.horizontal.3")
            }
        }
        .navigationTitle("MonkeyGram")
    }
}

@available(iOS 16.0, *)
private struct MonkeyGramBalancesView: View {
    @EnvironmentObject var store: Store
    @State private var stars = ""
    @State private var ton = ""
    @State private var invalidAmount = false

    var body: some View {
        Form {
            Section("Текущие визуальные балансы") {
                LabeledContent("Stars", value: Fmt.int(store.wallet.stars))
                LabeledContent("TON", value: Fmt.dec(store.wallet.ton))
            }
            Section("Установить баланс") {
                TextField("Stars", text: $stars).keyboardType(.numberPad)
                TextField("TON", text: $ton).keyboardType(.decimalPad)
                Button("Сохранить", action: save)
                    .disabled(stars.isEmpty && ton.isEmpty)
            }
        }
        .navigationTitle("Балансы")
        .alert("Введите корректную сумму", isPresented: $invalidAmount) {
            Button("OK", role: .cancel) {}
        }
    }

    private func save() {
        let starsInput = stars.trimmingCharacters(in: .whitespacesAndNewlines)
        let tonInput = ton.trimmingCharacters(in: .whitespacesAndNewlines)
        let newStars = Int64(starsInput)
        let newTon = Double(tonInput.replacingOccurrences(of: ",", with: "."))
        guard starsInput.isEmpty || newStars.map({ $0 >= 0 }) == true,
              tonInput.isEmpty || newTon.map({ $0.isFinite && $0 >= 0 }) == true else {
            invalidAmount = true
            return
        }
        if let newStars = newStars { store.setStars(newStars) }
        if let newTon = newTon { store.setTon(newTon) }
        stars = ""
        ton = ""
    }
}

@available(iOS 16.0, *)
private struct MonkeyGramOptionsView: View {
    @EnvironmentObject var store: Store
    @State private var showSaleResult = false
    @State private var sold = 0

    var body: some View {
        List {
            Section {
                Toggle("Визуально изменять сообщения", isOn: $store.canEditVisually)
                Toggle("Подарки себе от собеседника", isOn: $store.canReceiveVisually)
            }

            Section {
                NavigationLink("Локальные чаты") { ChatsListView() }
                NavigationLink("Локальный кошелёк") { WalletView() }
            }

            Section("Мои визуальные подарки") {
                Button("Продать все подарки за 15–100 ⭐") {
                    sold = store.sellProfileGifts()
                    showSaleResult = true
                }
                .disabled(store.sellableProfileGifts.isEmpty)
                ForEach(store.giftsReceived(by: "me")) { owned in
                    Label(owned.gift.name, systemImage: "gift")
                }
            }
        }
        .navigationTitle("Прочее")
        .alert(sold > 0 ? "Продано подарков: \(sold)" : "Баланс Stars достиг предела", isPresented: $showSaleResult) {
            Button("OK", role: .cancel) {}
        }
    }
}
