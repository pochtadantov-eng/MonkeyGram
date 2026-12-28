import SwiftUI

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

    private var canSend: Bool { amount > 0 && amount <= available }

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

                Text("Доступно: \(currency == .ton ? Fmt.dec(available) : Fmt.int(Int64(available))) \(currency.symbol)")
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
