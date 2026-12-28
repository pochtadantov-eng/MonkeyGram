import SwiftUI

@main
struct MonkeyGramApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

struct Wallet: Equatable {
    var stars = 500_000
    var ton = 125.40
    var gram = 50_000
}

struct Gift: Identifiable {
    let id = UUID(); let name: String; let emoji: String; let price: Int; let currency: String; let premium: Bool
}

struct Operation: Identifiable { let id = UUID(); let title: String; let detail: String; let amount: String; let date = Date() }

struct ContentView: View {
    @State private var tab = 0
    @State private var wallet = Wallet()
    @State private var operations: [Operation] = [
        Operation(title: "Начальный баланс", detail: "Визуальный баланс MonkeyGram", amount: "+500 000 ⭐")
    ]
    @State private var sentGift: Gift?
    @State private var moneyAmount = ""
    @State private var showMoney = false
    @State private var showStore = false
    @State private var notice = ""
    @State private var chatTaps = 0

    private let gifts = [
        Gift(name: "Розовое сердце", emoji: "💝", price: 250, currency: "⭐", premium: false),
        Gift(name: "Золотая звезда", emoji: "🌟", price: 1_000, currency: "⭐", premium: false),
        Gift(name: "Подарок NFT", emoji: "🎁", price: 5_000, currency: "⭐", premium: false),
        Gift(name: "Премиум на месяц", emoji: "⭐", price: 1_500, currency: "⭐", premium: true),
        Gift(name: "Gram Monkey", emoji: "🐒", price: 15_000, currency: "GRAM", premium: false)
    ]

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack { chats }
                .tabItem { Label("Чаты", systemImage: "message.fill") }.tag(0)
                .onTapGesture { chatTaps += 1; if chatTaps >= 3 { tab = 1; chatTaps = 0 } }
            NavigationStack { monkeygram }.tabItem { Label("MonkeyGram", systemImage: "sparkles") }.tag(1)
        }
        .tint(.orange)
        .alert("MonkeyGram", isPresented: Binding(get: { !notice.isEmpty }, set: { if !$0 { notice = "" } })) { Button("ОК") {} } message: { Text(notice) }
        .sheet(isPresented: $showStore) { store }
        .sheet(isPresented: $showMoney) { moneySheet }
    }

    var chats: some View {
        List {
            Section { HStack { Circle().fill(.orange).frame(width: 48, height: 48).overlay(Text("🐒")); VStack(alignment: .leading) { Text("MonkeyGram").font(.headline); Text("Визуальная экономика активна").font(.subheadline).foregroundStyle(.secondary) }; Spacer(); Text("сейчас").font(.caption).foregroundStyle(.secondary) } }
            Section("Диалоги") {
                chatRow("Алексей", "Проверь новый подарок!", "А")
                chatRow("Марина", "Отправила тебе Gram", "М")
            }
        }.navigationTitle("Telegram")
    }

    func chatRow(_ name: String, _ text: String, _ letter: String) -> some View {
        NavigationLink { ChatView(name: name, sentGift: $sentGift, onGift: { showStore = true }, onMoney: { showMoney = true }) } label: { HStack { Circle().fill(.blue).frame(width: 44, height: 44).overlay(Text(letter).foregroundStyle(.white)); VStack(alignment: .leading) { Text(name).font(.headline); Text(text).font(.subheadline).foregroundStyle(.secondary) } } }
    }

    var monkeygram: some View {
        ScrollView { VStack(alignment: .leading, spacing: 18) {
            HStack { VStack(alignment: .leading) { Text("MonkeyGram").font(.largeTitle.bold()); Text("Визуальные активы на этом устройстве").foregroundStyle(.secondary) }; Spacer(); Text("🐒").font(.system(size: 44)) }
            balanceCard
            Button { showStore = true } label: { Label("Открыть маркет подарков", systemImage: "gift.fill").frame(maxWidth: .infinity).padding().background(.orange.gradient).foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 16)) }
            Text("Возможности").font(.title2.bold())
            feature("Единый баланс Gram", "Stars и TON конвертируются в визуальные Gram")
            feature("Подарки и NFT", "Покупка и отправка в локальном чате")
            feature("Локализация сообщений", "Добавить сообщение и изменить локал через удержание")
        }.padding() }.navigationTitle("Обзор").navigationBarTitleDisplayMode(.inline)
    }

    var balanceCard: some View { VStack(alignment: .leading, spacing: 12) { Text("Моя карточка").font(.headline); metric("G", "Gram", "\(wallet.gram.formatted())"); Text("Внутри MonkeyGram все визуальные активы используют единый баланс Gram").font(.caption).foregroundStyle(.secondary) }.padding().background(.thinMaterial).clipShape(RoundedRectangle(cornerRadius: 20)) }
    func metric(_ icon: String, _ title: String, _ value: String) -> some View { VStack(alignment: .leading) { Text(icon).font(.title2); Text(value).font(.headline); Text(title).font(.caption).foregroundStyle(.secondary) }.frame(maxWidth: .infinity, alignment: .leading) }
    func feature(_ title: String, _ detail: String) -> some View { HStack { Image(systemName: "checkmark.circle.fill").foregroundStyle(.green); VStack(alignment: .leading) { Text(title).font(.headline); Text(detail).font(.subheadline).foregroundStyle(.secondary) } } }

    var walletView: some View { List { Section { metric("G", "Gram", "\(wallet.gram.formatted())") } header: { Text("Единый баланс") }; Section("Операции") { ForEach(operations) { op in HStack { VStack(alignment: .leading) { Text(op.title); Text(op.detail).font(.caption).foregroundStyle(.secondary) }; Spacer(); Text(op.amount).foregroundStyle(op.amount.first == "+" ? .green : .primary) } } } }.navigationTitle("Баланс Gram") }

    var store: some View { NavigationStack { List(gifts) { gift in Button { buy(gift) } label: { HStack { Text(gift.emoji).font(.largeTitle); VStack(alignment: .leading) { Text(gift.name).font(.headline); Text(gift.premium ? "Появится ⭐ в профиле получателя" : "Визуальный подарок в чате").font(.caption).foregroundStyle(.secondary) }; Spacer(); Text("\(gift.price.formatted()) \(gift.currency)").bold() } } }.navigationTitle("Маркет подарков").toolbar { Button("Готово") { showStore = false } } } }
    var moneySheet: some View { NavigationStack { Form { Section("Получатель") { Text("Алексей"); TextField("Сумма Gram", text: $moneyAmount).keyboardType(.numberPad) }; Button("Отправить визуально") { let n = Int(moneyAmount) ?? 0; guard n > 0, n <= wallet.gram else { notice = "Недостаточно Gram"; return }; wallet.gram -= n; operations.insert(Operation(title: "Перевод Gram", detail: "Алексей · только визуально", amount: "-\(n.formatted()) G"), at: 0); showMoney = false; moneyAmount = ""; notice = "Перевод показан в чате на этом устройстве" } }.navigationTitle("Отправить деньги").toolbar { Button("Отмена") { showMoney = false } } } }
    func buy(_ gift: Gift) { if gift.currency == "⭐" { guard wallet.stars >= gift.price else { notice = "Недостаточно Stars"; return }; wallet.stars -= gift.price } else if gift.currency == "GRAM" { guard wallet.gram >= gift.price else { notice = "Недостаточно Gram"; return }; wallet.gram -= gift.price } else { guard wallet.ton >= Double(gift.price) else { notice = "Недостаточно TON"; return }; wallet.ton -= Double(gift.price) }; operations.insert(Operation(title: gift.name, detail: "Визуальная покупка", amount: "-\(gift.price) \(gift.currency)"), at: 0); sentGift = gift; showStore = false; notice = "Подарок отправлен визуально в чат" }
}

struct ChatView: View {
    let name: String; @Binding var sentGift: Gift?; let onGift: () -> Void; let onMoney: () -> Void
    @State private var text = ""; @State private var showOptions = false
    var body: some View { VStack { ScrollView { VStack(alignment: .leading, spacing: 10) { Text("Сегодня").font(.caption).foregroundStyle(.secondary).frame(maxWidth: .infinity); bubble("Привет! Зажми сообщение, чтобы открыть MonkeyGram", false); if let gift = sentGift { bubble("\(gift.emoji) \(gift.name) · визуально отправлено", true) } }.padding() }; HStack { TextField("Сообщение", text: $text).textFieldStyle(.roundedBorder); Button { } label: { Image(systemName: "paperplane.fill") } }.padding() }.navigationTitle(name).toolbar { ToolbarItem(placement: .topBarTrailing) { Menu { Button("Отправить подарок", action: onGift); Button("Отправить деньги", action: onMoney) } label: { Image(systemName: "ellipsis.circle") } } }.confirmationDialog("Действия MonkeyGram", isPresented: $showOptions) { Button("Добавить соо") { }; Button("Изменить локал") { }; Button("Отмена", role: .cancel) {} } }
    func bubble(_ value: String, _ mine: Bool) -> some View { Text(value).padding(10).background(mine ? Color.orange.opacity(0.2) : Color.gray.opacity(0.15)).clipShape(RoundedRectangle(cornerRadius: 14)).frame(maxWidth: .infinity, alignment: mine ? .trailing : .leading).onLongPressGesture { showOptions = true } }
}
