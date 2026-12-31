import SwiftUI

@available(iOS 16.0, *)
struct StarsBalanceView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        List {
            Section {
                BigBalanceCard(
                    title: "Stars",
                    amount: Fmt.int(store.wallet.stars),
                    symbol: "⭐",
                    gradient: TG.starsGradient
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            Section {
                Button { } label: { Label("Купить Stars", systemImage: "plus.circle.fill") }
                Button { } label: { Label("Отправить в подарок", systemImage: "paperplane.fill") }
            }

            Section("История операций") {
                let ops = store.operations(for: .stars)
                if ops.isEmpty {
                    Text("Нет операций").font(.caption).foregroundStyle(.secondary)
                } else {
                    ForEach(ops.prefix(100)) { OperationRow(op: $0) }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Stars")
    }
}

@available(iOS 16.0, *)
struct TonBalanceView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        List {
            Section {
                BigBalanceCard(
                    title: "TON",
                    amount: Fmt.dec(store.wallet.ton),
                    symbol: "💎",
                    gradient: TG.tonGradient
                )
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            Section {
                Button { } label: { Label("Пополнить TON", systemImage: "plus.circle.fill") }
                Button { } label: { Label("Отправить", systemImage: "paperplane.fill") }
                Button { } label: { Label("Обменять в Gram", systemImage: "arrow.left.arrow.right") }
            }

            Section("История операций") {
                let ops = store.operations(for: .ton)
                if ops.isEmpty {
                    Text("Нет операций").font(.caption).foregroundStyle(.secondary)
                } else {
                    ForEach(ops.prefix(100)) { OperationRow(op: $0) }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("TON")
    }
}

@available(iOS 16.0, *)
struct BigBalanceCard: View {
    let title: String
    let amount: String
    let symbol: String
    let gradient: LinearGradient

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased()).font(.caption).foregroundStyle(.white.opacity(0.85))
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(amount).font(.system(size: 42, weight: .heavy, design: .rounded).monospacedDigit())
                Text(symbol).font(.title2)
            }
            .foregroundStyle(.white)
            Text("Визуальный баланс").font(.caption2).foregroundStyle(.white.opacity(0.7))
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(gradient)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
