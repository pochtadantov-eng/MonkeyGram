import SwiftUI

struct GiftDetailView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let gift: Gift
    let peer: Peer
    var onSend: (Gift) -> Void

    @State private var note = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 28)
                        .fill(backdrop)
                        .aspectRatio(1, contentMode: .fit)
                        .padding(.horizontal, 40)
                    Text(gift.emoji).font(.system(size: 140))
                }

                VStack(spacing: 6) {
                    Text(gift.name).font(.title.bold())
                    if gift.tier == .nft, let left = gift.limitedLeft {
                        Text("NFT · редкость \(gift.rarity)% · осталось \(left)")
                            .font(.caption).foregroundStyle(.secondary)
                    } else if gift.tier == .premium {
                        Text("Telegram Premium")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }

                HStack(spacing: 6) {
                    Text(gift.currency.symbol)
                    Text(Fmt.int(gift.price)).font(.title2.bold().monospacedDigit())
                }
                .foregroundStyle(TG.stars)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Сообщение к подарку").font(.caption).foregroundStyle(.secondary)
                    TextField("Необязательно", text: $note, axis: .vertical)
                        .lineLimit(2...4)
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 12).fill(Color(.systemGray6)))
                }
                .padding(.horizontal)

                Button {
                    onSend(gift)
                    dismiss()
                } label: {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text(store.canAfford(gift) ? "Подарить — \(peer.name)" : "Недостаточно средств")
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(store.canAfford(gift) ? TG.accent : Color.gray)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
                .disabled(!store.canAfford(gift))
            }
            .padding(.vertical)
        }
        .navigationTitle(gift.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var backdrop: LinearGradient {
        if let hex = gift.backdrop {
            let c = Color(hex: hex)
            return LinearGradient(colors: [c.opacity(0.75), c], startPoint: .top, endPoint: .bottom)
        }
        return LinearGradient(colors: [TG.accent.opacity(0.4), TG.accent.opacity(0.9)], startPoint: .top, endPoint: .bottom)
    }
}
