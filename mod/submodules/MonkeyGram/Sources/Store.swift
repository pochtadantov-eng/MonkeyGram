import Foundation
import Combine

@available(iOS 13.0, *)
@MainActor
final class Store: ObservableObject {
    static let shared = Store()

    @Published var wallet: Wallet
    @Published var peers: [Peer]
    @Published var messages: [ChatMessage]
    @Published var ownedGifts: [OwnedGift]
    @Published var operations: [Operation]
    @Published var localeByChat: [String: String]   // peerId -> locale tag

    @Published private(set) var visualEdits: [UUID: String] = [:]
    @Published var canEditVisually = false { didSet { save() } }
    @Published var canReceiveVisually = false { didSet { save() } }

    private let defaults = UserDefaults.standard
    private let key = "monkeygram.state.v1"

    private init() {
        if let data = UserDefaults.standard.data(forKey: "monkeygram.state.v1"),
           let saved = try? JSONDecoder().decode(Snapshot.self, from: data) {
            self.wallet = saved.wallet
            self.peers = saved.peers
            self.messages = saved.messages
            self.ownedGifts = saved.ownedGifts
            self.operations = saved.operations
            self.localeByChat = saved.localeByChat
            self.visualEdits = saved.visualEdits ?? [:]
            self.canEditVisually = saved.canEditVisually ?? false
            self.canReceiveVisually = saved.canReceiveVisually ?? false
        } else {
            self.wallet = Wallet(stars: 500_000, ton: 125.4, gram: 50_000)
            self.peers = Seed.peers
            self.messages = Seed.initialMessages()
            self.ownedGifts = []
            self.operations = [
                Operation(kind: .topUp, currency: .stars, amount: 500_000, title: "Пополнение", subtitle: "Начальный баланс", date: Date()),
                Operation(kind: .topUp, currency: .ton,   amount: 125.4,   title: "Пополнение", subtitle: "Начальный баланс", date: Date()),
                Operation(kind: .topUp, currency: .gram,  amount: 50_000,  title: "Пополнение", subtitle: "Начальный баланс", date: Date())
            ]
            self.localeByChat = [:]
        }
    }

    struct Snapshot: Codable {
        var wallet: Wallet
        var peers: [Peer]
        var messages: [ChatMessage]
        var ownedGifts: [OwnedGift]
        var operations: [Operation]
        var localeByChat: [String: String]
        var visualEdits: [UUID: String]?
        var canEditVisually: Bool?
        var canReceiveVisually: Bool?
    }

    func save() {
        let snap = Snapshot(wallet: wallet, peers: peers, messages: messages, ownedGifts: ownedGifts, operations: operations, localeByChat: localeByChat, visualEdits: visualEdits, canEditVisually: canEditVisually,
                            canReceiveVisually: canReceiveVisually)
        if let data = try? JSONEncoder().encode(snap) {
            defaults.set(data, forKey: key)
        }
    }

    // MARK: balance

    func setStars(_ value: Int64) {
        wallet.stars = max(0, value)
        operations.insert(Operation(kind: .topUp, currency: .stars, amount: Double(value), title: "Баланс изменён", subtitle: "MonkeyGram", date: Date()), at: 0)
        save()
    }

    func setTon(_ value: Double) {
        guard value.isFinite else { return }
        wallet.ton = max(0, value)
        operations.insert(Operation(kind: .topUp, currency: .ton, amount: value, title: "Баланс изменён", subtitle: "MonkeyGram", date: Date()), at: 0)
        save()
    }

    func setGram(_ value: Int64) {
        wallet.gram = max(0, value)
        operations.insert(Operation(kind: .topUp, currency: .gram, amount: Double(value), title: "Баланс изменён", subtitle: "MonkeyGram", date: Date()), at: 0)
        save()
    }

    // MARK: chat

    func messages(for peerId: String) -> [ChatMessage] {
        messages.filter { $0.peerId == peerId }.sorted { $0.date < $1.date }
    }

    func sendText(_ text: String, to peerId: String, fromMe: Bool = true) {
        guard !text.isEmpty else { return }
        let m = ChatMessage(peerId: peerId, fromMe: fromMe, kind: .text, text: text, date: Date())
        messages.append(m)
        save()
    }

    func insertSyntheticMessage(after messageId: UUID, text: String, fromMe: Bool) {
        guard let idx = messages.firstIndex(where: { $0.id == messageId }) else { return }
        let base = messages[idx]
        let newMsg = ChatMessage(peerId: base.peerId, fromMe: fromMe, kind: .text, text: text, date: base.date.addingTimeInterval(1), synthetic: true)
        messages.insert(newMsg, at: idx + 1)
        save()
    }

    func cycleLocale(for peerId: String) -> String {
        let current = localeByChat[peerId] ?? "ru"
        let idx = Seed.localeCycle.firstIndex(of: current) ?? 0
        let next = Seed.localeCycle[(idx + 1) % Seed.localeCycle.count]
        localeByChat[peerId] = next
        save()
        return next
    }

    func localeTag(for peerId: String) -> String {
        localeByChat[peerId] ?? "ru"
    }

    func editVisually(_ messageId: UUID, text: String) {
        guard canEditVisually, !text.isEmpty,
              messages.contains(where: { $0.id == messageId && $0.kind == .text }) else { return }
        visualEdits[messageId] = text
        save()
    }

    func displayText(for message: ChatMessage) -> String {
        if let edited = visualEdits[message.id] { return edited }
        let tag = localeTag(for: message.peerId)
        if message.kind != .text { return message.text }
        return Seed.translate(message.text, to: tag)
    }

    // MARK: gifts

    func canAfford(_ gift: Gift) -> Bool {
        switch gift.currency {
        case .stars: return wallet.stars >= gift.price
        case .ton:   return wallet.ton >= Double(gift.price)
        case .gram:  return wallet.gram >= gift.price
        }
    }

    func sendGift(_ gift: Gift, to peer: Peer, delivery: GiftDelivery, note: String) -> GiftReceipt? {
        guard gift.price > 0 else { return nil }
        if delivery.isIncoming {
            guard canReceiveVisually else { return nil }
        } else {
            guard canAfford(gift) else { return nil }
            switch gift.currency {
            case .stars: wallet.stars -= gift.price
            case .ton: wallet.ton -= Double(gift.price)
            case .gram: wallet.gram -= gift.price
            }
            operations.insert(Operation(kind: .giftBuy, currency: gift.currency, amount: -Double(gift.price),
                                        title: "Подарок: \(gift.name)", subtitle: peer.name, date: Date(), peerId: peer.id), at: 0)
        }

        let price = "\(Fmt.int(gift.price)) \(gift.currency.symbol)"
        let displayName = gift.collectibleNumber.map { "\(gift.name) #\($0)" } ?? gift.name
        let title: String
        switch delivery {
        case .sent: title = "Вы подарили «\(displayName)» пользователю \(peer.name)"
        case .transferred: title = "\(peer.name) передал(а) вам «\(displayName)»"
        case .purchased: title = "\(peer.name) купил(а) вам «\(displayName)» за \(price)"
        }
        let date = Date()
        let giftNote = note.isEmpty ? nil : note
        ownedGifts.append(OwnedGift(ownerPeerId: delivery.isIncoming ? "me" : peer.id,
                                    fromPeerId: delivery.isIncoming ? peer.id : "me",
                                    gift: gift, date: date, message: giftNote))
        let bubble = ChatMessage(peerId: peer.id, fromMe: !delivery.isIncoming, kind: .gift,
                                 text: title, date: date, giftId: gift.id, giftNote: giftNote, synthetic: true)
        messages.append(bubble)
        save()
        return GiftReceipt(id: bubble.id, gift: gift, title: title)
    }

    var sellableProfileGifts: [OwnedGift] {
        ownedGifts.filter { $0.ownerPeerId == "me" && $0.gift.isRegularVisualGift }
    }

    func sellProfileGifts() -> Int {
        let eligible = sellableProfileGifts
        guard !eligible.isEmpty else { return 0 }
        var proceeds: Int64 = 0
        for owned in eligible {
            let (total, overflow) = proceeds.addingReportingOverflow(owned.gift.price)
            guard !overflow else { return 0 }
            proceeds = total
        }
        let (balance, overflow) = wallet.stars.addingReportingOverflow(proceeds)
        guard !overflow else { return 0 }
        let ids = Set(eligible.map(\.id))
        ownedGifts.removeAll { ids.contains($0.id) }
        wallet.stars = balance
        operations.insert(Operation(kind: .giftSale, currency: .stars, amount: Double(proceeds),
                                    title: "Продажа визуальных подарков", subtitle: "Подарков: \(eligible.count)", date: Date()), at: 0)
        save()
        return eligible.count
    }

    func giftsReceived(by peerId: String) -> [OwnedGift] {
        ownedGifts.filter { $0.ownerPeerId == peerId }.sorted { $0.date > $1.date }
    }

    // MARK: money

    func sendMoney(amount: Double, currency: Currency, to peerId: String, note: String? = nil) -> Bool {
        guard amount.isFinite, amount > 0 else { return false }
        switch currency {
        case .stars:
            guard let units = Int64(exactly: amount), wallet.stars >= units else { return false }
            wallet.stars -= units
        case .ton:
            guard wallet.ton >= amount else { return false }
            wallet.ton -= amount
        case .gram:
            guard let units = Int64(exactly: amount), wallet.gram >= units else { return false }
            wallet.gram -= units
            wallet.ton = max(0, wallet.ton - amount / 1000)
        }

        let peerName = peers.first(where: { $0.id == peerId })?.name ?? "пользователю"
        let op = Operation(
            kind: .transfer,
            currency: currency,
            amount: -amount,
            title: "Перевод",
            subtitle: "Отправлено — \(peerName)",
            date: Date(),
            peerId: peerId
        )
        operations.insert(op, at: 0)

        let bubble = ChatMessage(
            peerId: peerId,
            fromMe: true,
            kind: .money,
            text: note ?? "\(Fmt.dec(amount)) \(currency.symbol)",
            date: Date(),
            transferAmount: amount,
            transferCurrency: currency
        )
        messages.append(bubble)
        save()
        return true
    }

    func operations(for currency: Currency) -> [Operation] {
        operations.filter { $0.currency == currency }
    }

    // MARK: last chat preview

    func lastMessage(for peerId: String) -> ChatMessage? {
        messages.filter { $0.peerId == peerId }.max(by: { $0.date < $1.date })
    }

    // MARK: reset

    func reset() {
        wallet = Wallet(stars: 500_000, ton: 125.4, gram: 50_000)
        peers = Seed.peers
        messages = Seed.initialMessages()
        ownedGifts = []
        operations = [
            Operation(kind: .topUp, currency: .stars, amount: 500_000, title: "Пополнение", subtitle: "Сброс", date: Date())
        ]
        localeByChat = [:]
        visualEdits = [:]
        canEditVisually = false
        canReceiveVisually = false
        save()
    }
}
