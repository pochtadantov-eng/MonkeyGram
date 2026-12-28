import Foundation

enum Seed {
    static let me = Peer(
        id: "me",
        name: "Вы",
        handle: "@you",
        bio: "MonkeyGram user",
        lastSeen: "в сети",
        avatarInitial: "Я",
        hasPremium: true
    )

    static let peers: [Peer] = [
        Peer(id: "p-alex",   name: "Алексей",     handle: "@alex_dev",    bio: "iOS developer", lastSeen: "был(а) недавно", avatarInitial: "А", hasPremium: true),
        Peer(id: "p-marina", name: "Марина",      handle: "@marina",      bio: "Любитель подарков", lastSeen: "в сети", avatarInitial: "М", hasPremium: false),
        Peer(id: "p-dmitry", name: "Дмитрий",     handle: "@dmitry_s",    bio: "Крипто-энтузиаст", lastSeen: "был(а) 5 мин назад", avatarInitial: "Д", hasPremium: true),
        Peer(id: "p-sofia",  name: "София",       handle: "@sofia_art",   bio: "Digital artist", lastSeen: "в сети", avatarInitial: "С", hasPremium: false),
        Peer(id: "p-artem",  name: "Артём",       handle: "@artem",       bio: "Коллекционер NFT", lastSeen: "был(а) вчера", avatarInitial: "А", hasPremium: true),
        Peer(id: "p-nikita", name: "Никита",      handle: "@nikita_w",    bio: "Web3 explorer", lastSeen: "был(а) недавно", avatarInitial: "Н", hasPremium: false),
        Peer(id: "p-kate",   name: "Катя",        handle: "@kate_",       bio: "Photographer", lastSeen: "в сети", avatarInitial: "К", hasPremium: true)
    ]

    static func initialMessages() -> [ChatMessage] {
        let now = Date()
        func ago(_ m: Int) -> Date { now.addingTimeInterval(TimeInterval(-m * 60)) }
        return [
            ChatMessage(peerId: "p-alex",   fromMe: false, kind: .text, text: "Привет! Как сам?",         date: ago(180)),
            ChatMessage(peerId: "p-alex",   fromMe: true,  kind: .text, text: "Нормально, работаю",       date: ago(170)),
            ChatMessage(peerId: "p-alex",   fromMe: false, kind: .text, text: "Проверь новый мод 🐒",     date: ago(60)),

            ChatMessage(peerId: "p-marina", fromMe: false, kind: .text, text: "Я тебе Gram отправила 💎", date: ago(240)),
            ChatMessage(peerId: "p-marina", fromMe: true,  kind: .text, text: "Спасибо! А я тебе подарок", date: ago(230)),

            ChatMessage(peerId: "p-dmitry", fromMe: false, kind: .text, text: "Ты видел новый дроп NFT?", date: ago(1440)),
            ChatMessage(peerId: "p-dmitry", fromMe: true,  kind: .text, text: "Да, забрал Lunar Monkey",  date: ago(1430)),

            ChatMessage(peerId: "p-sofia",  fromMe: false, kind: .text, text: "Привет, как дела?",        date: ago(360)),
            ChatMessage(peerId: "p-artem",  fromMe: false, kind: .text, text: "Коллекция растёт 🚀",      date: ago(720)),
            ChatMessage(peerId: "p-nikita", fromMe: false, kind: .text, text: "Го в онлайн",              date: ago(2880)),
            ChatMessage(peerId: "p-kate",   fromMe: false, kind: .text, text: "Фото скинула, глянь",      date: ago(5760))
        ]
    }

    static let localeCycle: [String] = ["ru", "en", "emoji"]

    static let localeDict: [String: [String: String]] = [
        "en": [
            "Привет! Как сам?": "Hey! How are you?",
            "Нормально, работаю": "Doing fine, working",
            "Проверь новый мод 🐒": "Check out the new mod 🐒",
            "Я тебе Gram отправила 💎": "I sent you Gram 💎",
            "Спасибо! А я тебе подарок": "Thanks! And I have a gift for you",
            "Ты видел новый дроп NFT?": "Did you see the new NFT drop?",
            "Да, забрал Lunar Monkey": "Yes, I grabbed Lunar Monkey",
            "Привет, как дела?": "Hi, how are you?",
            "Коллекция растёт 🚀": "Collection is growing 🚀",
            "Го в онлайн": "Let's go online",
            "Фото скинула, глянь": "Sent the photo, check it"
        ]
    ]

    static func translate(_ text: String, to tag: String) -> String {
        if tag == "ru" { return text }
        if tag == "emoji" {
            return text.map { c -> String in
                if c.isLetter { return "🔤" }
                if c.isNumber { return "🔢" }
                return String(c)
            }.joined()
        }
        return localeDict[tag]?[text] ?? text
    }
}
