import Foundation

enum GiftCatalog {
    static let all: [Gift] = regular + premium + nft

    static let regular: [Gift] = [
        Gift(id: "r-heart",  name: "Сердце",       emoji: "❤️", price: 15,    currency: .stars, tier: .regular, rarity: 0, limitedLeft: nil, backdrop: nil),
        Gift(id: "r-rose",   name: "Роза",         emoji: "🌹", price: 25,    currency: .stars, tier: .regular, rarity: 0, limitedLeft: nil, backdrop: nil),
        Gift(id: "r-cake",   name: "Тортик",       emoji: "🎂", price: 50,    currency: .stars, tier: .regular, rarity: 0, limitedLeft: nil, backdrop: nil),
        Gift(id: "r-bouquet",name: "Букет",        emoji: "💐", price: 100,   currency: .stars, tier: .regular, rarity: 0, limitedLeft: nil, backdrop: nil),
        Gift(id: "r-star",   name: "Звезда",       emoji: "⭐", price: 150,   currency: .stars, tier: .regular, rarity: 0, limitedLeft: nil, backdrop: nil),
        Gift(id: "r-cup",    name: "Кубок",        emoji: "🏆", price: 250,   currency: .stars, tier: .regular, rarity: 0, limitedLeft: nil, backdrop: nil),
        Gift(id: "r-rocket", name: "Ракета",       emoji: "🚀", price: 500,   currency: .stars, tier: .regular, rarity: 0, limitedLeft: nil, backdrop: nil),
        Gift(id: "r-diamond",name: "Бриллиант",    emoji: "💎", price: 1000,  currency: .stars, tier: .regular, rarity: 0, limitedLeft: nil, backdrop: nil),
        Gift(id: "r-crown",  name: "Корона",       emoji: "👑", price: 2500,  currency: .stars, tier: .regular, rarity: 0, limitedLeft: nil, backdrop: nil)
    ]

    static let premium: [Gift] = [
        Gift(id: "p-1m",  name: "Premium на месяц", emoji: "⭐", price: 1500,  currency: .stars, tier: .premium, rarity: 30, limitedLeft: nil, backdrop: "FFB74D"),
        Gift(id: "p-3m",  name: "Premium на 3 месяца", emoji: "⭐", price: 3800,  currency: .stars, tier: .premium, rarity: 45, limitedLeft: nil, backdrop: "FF9800"),
        Gift(id: "p-6m",  name: "Premium на 6 месяцев", emoji: "⭐", price: 7000,  currency: .stars, tier: .premium, rarity: 60, limitedLeft: nil, backdrop: "FF7043"),
        Gift(id: "p-1y",  name: "Premium на год",    emoji: "⭐", price: 12500, currency: .stars, tier: .premium, rarity: 75, limitedLeft: nil, backdrop: "F4511E")
    ]

    static let nft: [Gift] = [
        Gift(id: "n-monkey",  name: "Lunar Monkey",   emoji: "🐒",  price: 5000,   currency: .stars, tier: .nft, rarity: 15, limitedLeft: 1200,  backdrop: "7C4DFF", collectibleNumber: 138),
        Gift(id: "n-crystal", name: "Crystal Heart",  emoji: "💠",  price: 6, currency: .ton, tier: .nft, rarity: 22, limitedLeft: 800,   backdrop: "00B0FF", collectibleNumber: 265),
        Gift(id: "n-torch",   name: "Eternal Torch",  emoji: "🔥",  price: 10000,  currency: .stars, tier: .nft, rarity: 30, limitedLeft: 500,   backdrop: "FF6E40", collectibleNumber: 392),
        Gift(id: "n-helmet",  name: "Helmet of Zeus", emoji: "⛑",   price: 12, currency: .ton, tier: .nft, rarity: 42, limitedLeft: 300,   backdrop: "00BFA5", collectibleNumber: 519),
        Gift(id: "n-swan",    name: "Golden Swan",    emoji: "🦢",  price: 25000,  currency: .stars, tier: .nft, rarity: 55, limitedLeft: 150,   backdrop: "FFD600", collectibleNumber: 646),
        Gift(id: "n-phoenix", name: "Phoenix Feather",emoji: "🪶",  price: 18, currency: .ton, tier: .nft, rarity: 70, limitedLeft: 80,    backdrop: "F50057", collectibleNumber: 773),
        Gift(id: "n-dragon",  name: "Pixel Dragon",   emoji: "🐉",  price: 60000,  currency: .stars, tier: .nft, rarity: 85, limitedLeft: 30,    backdrop: "6200EA", collectibleNumber: 900),
        Gift(id: "n-galaxy",  name: "Galaxy Egg",     emoji: "🥚",  price: 24, currency: .ton, tier: .nft, rarity: 100, limitedLeft: 10,  backdrop: "1A237E", collectibleNumber: 1027)
    ]

    static func gift(id: String) -> Gift? {
        all.first(where: { $0.id == id })
    }
}
