import Foundation

enum Currency: String, Codable, CaseIterable, Identifiable {
    case stars, ton, gram
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .stars: return "⭐"
        case .ton: return "💎"
        case .gram: return "G"
        }
    }
    var title: String {
        switch self {
        case .stars: return "Stars"
        case .ton: return "TON"
        case .gram: return "Gram"
        }
    }
}

enum GiftTier: String, Codable {
    case regular, premium, nft
}

struct Gift: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var emoji: String
    var price: Int64
    var currency: Currency
    var tier: GiftTier
    var rarity: Int        // 0 for regular, 15..100 for NFT, special for premium
    var limitedLeft: Int?
    var backdrop: String?  // hex color for NFT backdrop
    var collectibleNumber: Int?

    var isRegularVisualGift: Bool {
        tier == .regular && currency == .stars && (15...100).contains(price)
    }
}

enum GiftDelivery: String, CaseIterable, Identifiable {
    case sent, transferred, purchased

    var id: String { rawValue }
    var isIncoming: Bool { self != .sent }
}

struct GiftReceipt: Identifiable {
    let id: UUID
    let gift: Gift
    let title: String
}

struct Peer: Identifiable, Codable, Hashable {
    var id: String
    var name: String
    var handle: String
    var bio: String
    var lastSeen: String
    var avatarInitial: String
    var hasPremium: Bool
}

struct ChatMessage: Identifiable, Codable, Hashable {
    enum Kind: String, Codable { case text, gift, money }
    var id: UUID = UUID()
    var peerId: String
    var fromMe: Bool
    var kind: Kind
    var text: String
    var date: Date
    var giftId: String?
    var giftNote: String?
    var transferAmount: Double?
    var transferCurrency: Currency?
    var localeTag: String?    // when locale was changed
    var synthetic: Bool = false
}

struct OwnedGift: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var ownerPeerId: String
    var fromPeerId: String
    var gift: Gift
    var date: Date
    var message: String?
}

struct Operation: Identifiable, Codable, Hashable {
    enum Kind: String, Codable { case topUp, send, giftBuy, giftSale, transfer }
    var id: UUID = UUID()
    var kind: Kind
    var currency: Currency
    var amount: Double     // signed, negative for spend
    var title: String
    var subtitle: String
    var date: Date
    var peerId: String?
}

struct Wallet: Codable, Equatable {
    var stars: Int64
    var ton: Double
    var gram: Int64
}
