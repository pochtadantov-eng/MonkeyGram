import Foundation
import SwiftUI
import Combine

@MainActor
final class Store: ObservableObject {
    static let shared = Store()

    @Published var wallet: Wallet
    @Published var peers: [Peer]
    @Published var messages: [ChatMessage]
    @Published var ownedGifts: [OwnedGift]
    @Published var operations: [Operation]
    @Published var localeByChat: [String: String]   // peerId -> locale tag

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
    }

    func save() {
        let snap = Snapshot(wallet: wallet, peers: peers, messages: messages, ownedGifts: ownedGifts, operations: operations, localeByChat: localeByChat)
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

    func displayText(for message: ChatMessage) -> String {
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

    @discardableResult
    func sendGift(_ gift: Gift, to peerId: String, message: String? = nil) -> Bool {
        guard canAfford(gift) else { return false }
        switch gift.currency {
        case .stars:
            wallet.stars -= gift.price
            if gift.tier == .nft || gift.tier == .premium {
                wallet.gram = max(0, wallet.gram - gift.price / 10)
            }
        case .ton:
            wallet.ton -= Double(gift.price)
        case .gram:
            wallet.gram -= gift.price
        }

        let peerName = peers.first(where: { $0.id == peerId })?.name ?? "пользователю"
        let op = Operation(
            kind: .giftBuy,
            currency: gift.currency,
            amount: -Double(gift.price),
            title: "Подарок: \(gift.name)",
            subtitle: "Отправлен — \(peerName)",
            date: Date(),
            peerId: peerId
        )
        operations.insert(op, at: 0)

        let owned = OwnedGift(ownerPeerId: peerId, fromPeerId: "me", gift: gift, date: Date(), message: message)
        ownedGifts.append(owned)

        let bubble = ChatMessage(
            peerId: peerId,
            fromMe: true,
            kind: .gift,
            text: message ?? "Подарок \(gift.name)",
            date: Date(),
            giftId: gift.id
        )
        messages.append(bubble)
        save()
        return true
    }

    func giftsReceived(by peerId: String) -> [OwnedGift] {
        ownedGifts.filter { $0.ownerPeerId == peerId }.sorted { $0.date > $1.date }
    }

    // MARK: money

    func sendMoney(amount: Double, currency: Currency, to peerId: String, note: String? = nil) -> Bool {
        switch currency {
        case .stars:
            guard wallet.stars >= Int64(amount) else { return false }
            wallet.stars -= Int64(amount)
        case .ton:
            guard wallet.ton >= amount else { return false }
            wallet.ton -= amount
        case .gram:
            guard wallet.gram >= Int64(amount) else { return false }
            wallet.gram -= Int64(amount)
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
        save()
    }
}
