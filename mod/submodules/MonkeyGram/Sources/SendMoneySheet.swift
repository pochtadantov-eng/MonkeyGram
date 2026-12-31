import SwiftUI

@available(iOS 16.0, *)
struct SendMoneySheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let peer: Peer
    var onSend: (Double, Currency) -> Void

    @State private var amountText = ""
    @State private var currency: Currency = .gram
    @State private var note = ""

    private var amount: Double { Double(amountText.replacingOccurrences(of: ",", with: ".")) ?? 0 }

    private var available: Double {
        switch currency {
        case .stars: return Double(store.wallet.stars)
        case .ton: return store.wallet.ton
        case .gram: return Double(store.wallet.gram)
        }
    }

    private var canSend: Bool {
        guard amount > 0 && amount <= available else { return false }
        switch currency {
        case .stars: return Int64(exactly: amount).map { $0 <= store.wallet.stars } ?? false
        case .gram: return Int64(exactly: amount).map { $0 <= store.wallet.gram } ?? false
        case .ton: return true
        }
    }

    private var availableText: String {
        switch currency {
        case .stars: return Fmt.int(store.wallet.stars)
        case .gram: return Fmt.int(store.wallet.gram)
        case .ton: return Fmt.dec(store.wallet.ton)
        }
    }

    var body: some View {
        Form {
            Section("Получатель") {
                HStack {
                    AvatarView(peer: peer, size: 36)
                    VStack(alignment: .leading) {
                        Text(peer.name)
                        Text(peer.handle).font(.caption).foregroundStyle(.secondary)
                    }
                }
            }

            Section("Сумма") {
                Picker("Валюта", selection: $currency) {
                    Text("Gram").tag(Currency.gram)
                    Text("Stars").tag(Currency.stars)
                    Text("TON").tag(Currency.ton)
                }
                .pickerStyle(.segmented)

                HStack {
                    TextField("0", text: $amountText)
                        .keyboardType(.decimalPad)
                        .font(.title.monospacedDigit())
                    Text(currency.symbol).font(.title).foregroundStyle(.secondary)
                }

                Text("Доступно: \(availableText) \(currency.symbol)")
                    .font(.caption).foregroundStyle(.secondary)
            }

            Section("Сообщение") {
                TextField("Необязательно", text: $note)
            }

            Section {
                Button {
                    onSend(amount, currency)
                } label: {
                    Text(canSend ? "Отправить" : "Недостаточно средств")
                        .frame(maxWidth: .infinity)
                        .font(.headline)
                }
                .disabled(!canSend)
            }
        }
        .navigationTitle("Перевод")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
        }
    }
}
