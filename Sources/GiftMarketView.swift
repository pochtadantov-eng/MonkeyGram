import SwiftUI

struct GiftMarketView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let peer: Peer
    var onSend: (Gift) -> Void

    @State private var tab = 0

    var body: some View {
        VStack(spacing: 0) {
            BalanceHeader()
            Picker("", selection: $tab) {
                Text("Обычные").tag(0)
                Text("Премиум").tag(1)
                Text("NFT").tag(2)
            }
            .pickerStyle(.segmented)
            .padding()

            ScrollView {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 12), count: 2), spacing: 12) {
                    ForEach(currentList) { gift in
                        NavigationLink {
                            GiftDetailView(gift: gift, peer: peer) { g in
                                onSend(g)
                                dismiss()
                            }
                        } label: {
                            GiftCard(gift: gift)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Подарить — \(peer.name)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Закрыть") { dismiss() }
            }
        }
    }

    private var currentList: [Gift] {
        switch tab {
        case 1: return GiftCatalog.premium
        case 2: return GiftCatalog.nft
        default: return GiftCatalog.regular
        }
    }
}

struct BalanceHeader: View {
    @EnvironmentObject var store: Store

    var body: some View {
        HStack(spacing: 10) {
            BalancePill(symbol: "⭐", value: Fmt.int(store.wallet.stars), color: TG.stars)
            BalancePill(symbol: "💎", value: Fmt.dec(store.wallet.ton), color: TG.ton)
            BalancePill(symbol: "G", value: Fmt.int(store.wallet.gram), color: TG.gram)
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

struct BalancePill: View {
    let symbol: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 4) {
            Text(symbol)
            Text(value).font(.footnote.weight(.semibold)).monospacedDigit()
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(Capsule().fill(color.opacity(0.14)))
        .foregroundStyle(color)
    }
}

struct GiftCard: View {
    let gift: Gift

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(backdrop)
                    .aspectRatio(1, contentMode: .fit)
                Text(gift.emoji).font(.system(size: 54))
                if let left = gift.limitedLeft {
                    VStack {
                        HStack {
                            Spacer()
                            Text("· \(left)")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 6).padding(.vertical, 3)
                                .background(Capsule().fill(.black.opacity(0.4)))
                                .foregroundStyle(.white)
                                .padding(6)
                        }
                        Spacer()
                    }
                }
                if gift.tier == .nft {
                    VStack {
                        Spacer()
                        HStack {
                            Text("NFT · \(gift.rarity)%")
                                .font(.caption2.weight(.bold))
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(Capsule().fill(.black.opacity(0.4)))
                                .foregroundStyle(.white)
                                .padding(6)
                            Spacer()
                        }
                    }
                }
            }
            Text(gift.name).font(.subheadline.weight(.medium)).foregroundStyle(.primary).lineLimit(1)
            HStack(spacing: 4) {
                Text(gift.currency.symbol)
                Text(Fmt.int(gift.price)).monospacedDigit()
            }
            .font(.footnote.weight(.semibold))
            .foregroundStyle(TG.stars)
        }
    }

    private var backdrop: LinearGradient {
        if let hex = gift.backdrop {
            let c = Color(hex: hex)
            return LinearGradient(colors: [c.opacity(0.75), c], startPoint: .top, endPoint: .bottom)
        }
        return LinearGradient(
            colors: [Color(red: 1.0, green: 0.52, blue: 0.68), Color(red: 1.0, green: 0.78, blue: 0.36)],
            startPoint: .top, endPoint: .bottom
        )
    }
}
