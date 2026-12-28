import SwiftUI

struct PeerProfileView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let peer: Peer
    var onSendGift: (() -> Void)?

    @State private var showMarket = false
    @State private var sentGift: Gift?

    private var gifts: [OwnedGift] {
        store.giftsReceived(by: peer.id)
    }

    var body: some View {
        ZStack {
            List {
                Section {
                    VStack(spacing: 12) {
                        AvatarView(peer: peer, size: 96)
                        HStack(spacing: 6) {
                            Text(peer.name).font(.title2.bold())
                            if peer.hasPremium || gifts.contains(where: { $0.gift.tier == .premium }) {
                                Image(systemName: "star.fill").foregroundStyle(TG.stars)
                            }
                        }
                        Text(peer.handle).font(.subheadline).foregroundStyle(.secondary)
                        Text(peer.lastSeen).font(.caption).foregroundStyle(.secondary)

                        HStack(spacing: 20) {
                            ProfileAction(icon: "message.fill", title: "Чат") { dismiss() }
                            ProfileAction(icon: "gift.fill", title: "Подарок") { onSendGift?(); showMarket = true }
                            ProfileAction(icon: "banknote.fill", title: "Деньги") { }
                            ProfileAction(icon: "bell.fill", title: "Уведом.") { }
                        }
                        .padding(.top, 4)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .listRowBackground(Color.clear)
                }

                Section("Информация") {
                    HStack {
                        Image(systemName: "info.circle").foregroundStyle(TG.accent)
                        VStack(alignment: .leading) {
                            Text("О пользователе").font(.caption).foregroundStyle(.secondary)
                            Text(peer.bio)
                        }
                    }
                    HStack {
                        Image(systemName: "at").foregroundStyle(TG.accent)
                        VStack(alignment: .leading) {
                            Text("Имя пользователя").font(.caption).foregroundStyle(.secondary)
                            Text(peer.handle)
                        }
                    }
                }

                if !gifts.isEmpty {
                    Section("Подарки · \(gifts.count)") {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                            ForEach(gifts) { og in
                                GiftTileView(owned: og)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button { showMarket = true } label: { Label("Отправить подарок", systemImage: "gift") }
                    Button { } label: { Label("Отправить деньги", systemImage: "banknote") }
                    Button { } label: { Label("Поделиться контактом", systemImage: "square.and.arrow.up") }
                    Button(role: .destructive) { } label: { Label("Заблокировать", systemImage: "nosign") }
                } label: {
                    Image(systemName: "ellipsis").rotationEffect(.degrees(90))
                }
            }
        }
        .sheet(isPresented: $showMarket) {
            NavigationStack {
                GiftMarketView(peer: peer) { gift in
                    showMarket = false
                    if store.sendGift(gift, to: peer.id) {
                        sentGift = gift
                    }
                }
            }
        }
        .overlay {
            if let g = sentGift {
                GiftSendAnimationView(gift: g) { sentGift = nil }
            }
        }
    }
}

struct ProfileAction: View {
    let icon: String
    let title: String
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(TG.accent)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(TG.accent.opacity(0.12)))
                Text(title).font(.caption2).foregroundStyle(.primary)
            }
        }
    }
}

struct GiftTileView: View {
    let owned: OwnedGift

    var body: some View {
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(gradient)
                    .aspectRatio(1, contentMode: .fit)
                Text(owned.gift.emoji).font(.system(size: 36))
                if owned.gift.tier == .nft {
                    VStack {
                        HStack {
                            Spacer()
                            Text("\(owned.gift.rarity)%")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 6).padding(.vertical, 2)
                                .background(Capsule().fill(.black.opacity(0.4)))
                                .foregroundStyle(.white)
                                .padding(6)
                        }
                        Spacer()
                    }
                }
            }
            Text(owned.gift.name)
                .font(.caption2).lineLimit(1)
                .foregroundStyle(.primary)
        }
    }

    private var gradient: LinearGradient {
        if let hex = owned.gift.backdrop {
            let c = Color(hex: hex)
            return LinearGradient(colors: [c.opacity(0.85), c], startPoint: .top, endPoint: .bottom)
        }
        return LinearGradient(colors: [TG.accent.opacity(0.6), TG.accent], startPoint: .top, endPoint: .bottom)
    }
}

extension Color {
    init(hex: String) {
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self = Color(red: r, green: g, blue: b)
    }
}
