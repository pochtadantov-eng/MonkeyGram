import SwiftUI

@available(iOS 16.0, *)
struct WalletView: View {
    @EnvironmentObject var store: Store
    @State private var showSend = false
    @State private var animatingMoney: (amount: Double, currency: Currency)?

    var body: some View {
        ZStack {
            List {
                Section {
                    GramCard()
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }

                Section {
                    Button { showSend = true } label: {
                        Label("Отправить деньги", systemImage: "paperplane.fill")
                    }
                    Button { } label: {
                        Label("Пополнить", systemImage: "plus.circle.fill")
                    }
                    Button { } label: {
                        Label("Обменять", systemImage: "arrow.left.arrow.right")
                    }
                }

                Section("Операции по Gram") {
                    let ops = store.operations(for: .gram)
                    if ops.isEmpty {
                        Text("Нет операций").font(.caption).foregroundStyle(.secondary)
                    } else {
                        ForEach(ops.prefix(50)) { op in
                            OperationRow(op: op)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)

            if let m = animatingMoney {
                MoneyTransferAnimationView(amount: m.amount, currency: m.currency) {
                    animatingMoney = nil
                }
            }
        }
        .navigationTitle("Кошелёк")
        .sheet(isPresented: $showSend) {
            NavigationStack {
                PickRecipientAndSend { peer, amount, currency in
                    showSend = false
                    if store.sendMoney(amount: amount, currency: currency, to: peer.id) {
                        animatingMoney = (amount, currency)
                    }
                }
            }
        }
    }
}

@available(iOS 16.0, *)
struct GramCard: View {
    @EnvironmentObject var store: Store

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("MonkeyGram Card").font(.caption).foregroundStyle(.white.opacity(0.85))
                Spacer()
                Image(systemName: "sparkles").foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Доступно").font(.caption).foregroundStyle(.white.opacity(0.85))
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(Fmt.int(store.wallet.gram)).font(.largeTitle.bold().monospacedDigit())
                    Text("Gram").font(.title3)
                }
                .foregroundStyle(.white)
            }

            HStack {
                VStack(alignment: .leading) {
                    Text("Вместе с TON").font(.caption2).foregroundStyle(.white.opacity(0.7))
                    Text("≈ \(Fmt.dec(store.wallet.ton)) 💎").font(.footnote.weight(.medium)).foregroundStyle(.white)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("Карта").font(.caption2).foregroundStyle(.white.opacity(0.7))
                    Text("•• 7 331").font(.footnote.weight(.medium)).monospacedDigit().foregroundStyle(.white)
                }
            }
        }
        .padding(18)
        .background(TG.tonGradient)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}

@available(iOS 16.0, *)
struct PickRecipientAndSend: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    var onSend: (Peer, Double, Currency) -> Void

    @State private var selected: Peer?

    var body: some View {
        List {
            Section("Получатель") {
                ForEach(store.peers) { p in
                    Button {
                        selected = p
                    } label: {
                        HStack {
                            AvatarView(peer: p, size: 36)
                            Text(p.name)
                            Spacer()
                            if selected?.id == p.id {
                                Image(systemName: "checkmark").foregroundStyle(TG.accent)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .navigationTitle("Кому отправить")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) { Button("Отмена") { dismiss() } }
        }
        .sheet(item: $selected) { peer in
            NavigationStack {
                SendMoneySheet(peer: peer) { amount, currency in
                    selected = nil
                    onSend(peer, amount, currency)
                }
            }
        }
    }
}

@available(iOS 16.0, *)
struct OperationRow: View {
    @EnvironmentObject var store: Store
    let op: Operation

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(iconColor)
                .frame(width: 40, height: 40)
                .background(Circle().fill(iconColor.opacity(0.12)))

            VStack(alignment: .leading, spacing: 2) {
                Text(op.title).font(.body)
                Text(op.subtitle).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(amountStr)
                    .font(.body.weight(.medium).monospacedDigit())
                    .foregroundStyle(op.amount >= 0 ? Color.green : .primary)
                Text(Fmt.day(op.date)).font(.caption2).foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private var amountStr: String {
        let sign = op.amount >= 0 ? "+" : "−"
        let abs = Swift.abs(op.amount)
        let value = op.currency == .ton ? Fmt.dec(abs) : Fmt.int(Int64(abs))
        return "\(sign)\(value) \(op.currency.symbol)"
    }

    private var icon: String {
        switch op.kind {
        case .topUp: return "plus.circle.fill"
        case .send: return "paperplane.fill"
        case .giftBuy: return "gift.fill"
        case .giftSale: return "star.circle.fill"
        case .transfer: return "arrow.up.right.circle.fill"
        }
    }

    private var iconColor: Color {
        switch op.kind {
        case .topUp: return .green
        case .giftBuy, .giftSale: return TG.stars
        case .transfer: return TG.accent
        case .send: return TG.accent
        }
    }
}
