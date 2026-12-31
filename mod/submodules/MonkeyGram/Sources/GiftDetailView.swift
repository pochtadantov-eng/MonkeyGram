import SwiftUI

@available(iOS 16.0, *)
struct GiftDetailView: View {
    @EnvironmentObject var store: Store
    let gift: Gift
    let peer: Peer
    let incoming: Bool
    var onSend: (Gift, GiftDelivery, String) -> Void

    @State private var delivery: GiftDelivery = .transferred
    @State private var confirming = false
    @State private var submitted = false

    private var canSend: Bool {
        !submitted && (incoming ? store.canReceiveVisually : store.canAfford(gift))
    }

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
                    if let number = gift.collectibleNumber {
                        Text("#\(number)").font(.subheadline.monospacedDigit())
                    }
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

                if incoming {
                    Picker("Способ получения", selection: $delivery) {
                        Text("Передал(а)").tag(GiftDelivery.transferred)
                        Text("Купил(а)").tag(GiftDelivery.purchased)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                }

                Button {
                    confirming = true
                } label: {
                    HStack {
                        Image(systemName: "paperplane.fill")
                        Text(incoming ? "Получить визуально" : (canSend ? "Отправить" : "Недостаточно средств"))
                    }
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canSend ? TG.accent : Color.gray)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
                .disabled(!canSend)
            }
            .padding(.vertical)
        }
        .confirmationDialog("Визуальный подарок", isPresented: $confirming, titleVisibility: .visible) {
            Button("Отправить") {
                guard canSend else { return }
                submitted = true
                onSend(gift, incoming ? delivery : .sent, note.trimmingCharacters(in: .whitespacesAndNewlines))
            }
            Button("Отмена", role: .cancel) {}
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
