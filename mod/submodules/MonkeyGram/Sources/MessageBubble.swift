import SwiftUI
import UIKit

@available(iOS 16.0, *)
struct MessageBubble: View {
    @EnvironmentObject var store: Store
    let message: ChatMessage
    var onAddMessage: () -> Void = {}
    var onEditVisually: () -> Void = {}
    var onChangeLocale: () -> Void = {}

    var body: some View {
        HStack {
            if message.fromMe { Spacer(minLength: 40) }
            content
                .contextMenu {
                    Button { onAddMessage() } label: {
                        Label("Добавить сообщение", systemImage: "plus.bubble")
                    }
                    if store.canEditVisually && message.kind == .text {
                        Button { onEditVisually() } label: {
                            Label("Изменить визуально", systemImage: "pencil")
                        }
                    }
                    Button { onChangeLocale() } label: {
                        Label("Изменить локаль", systemImage: "character.book.closed")
                    }
                    Button { UIPasteboard.general.string = store.displayText(for: message) } label: {
                        Label("Копировать", systemImage: "doc.on.doc")
                    }
                }
            if !message.fromMe { Spacer(minLength: 40) }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch message.kind {
        case .text:
            textBubble
        case .gift:
            giftBubble
        case .money:
            moneyBubble
        }
    }

    private var textBubble: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(store.displayText(for: message))
                .font(.body)
                .foregroundStyle(.primary)
            HStack(spacing: 4) {
                if message.synthetic || store.visualEdits[message.id] != nil {
                    Image(systemName: "sparkle").font(.caption2).foregroundStyle(TG.accent.opacity(0.7))
                }
                Text(Fmt.time(message.date)).font(.caption2).foregroundStyle(.secondary)
                if message.fromMe {
                    Image(systemName: "checkmark").font(.caption2).foregroundStyle(TG.accent.opacity(0.7))
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(message.fromMe ? TG.outgoing : TG.incoming)
                .shadow(color: .black.opacity(0.06), radius: 1, x: 0, y: 1)
        )
    }

    private var giftBubble: some View {
        let gift = message.giftId.flatMap { GiftCatalog.gift(id: $0) }
        return VStack(spacing: 8) {
            if let g = gift {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(TG.giftGradient)
                        .frame(width: 180, height: 140)
                    VStack(spacing: 6) {
                        Text(g.emoji).font(.system(size: 60))
                        Text(g.name).font(.caption.weight(.semibold)).foregroundStyle(.white)
                    }
                }
            } else {
                Text("🎁").font(.system(size: 60))
            }
            Text(message.text).font(.footnote).foregroundStyle(.primary)
            if let note = message.giftNote {
                Text(note).font(.footnote)
            }
            if message.synthetic {
                Text("Визуальный подарок").font(.caption2).foregroundStyle(.secondary)
            }
            HStack(spacing: 4) {
                Text(Fmt.time(message.date)).font(.caption2).foregroundStyle(.secondary)
                if message.fromMe {
                    Image(systemName: "checkmark").font(.caption2).foregroundStyle(TG.accent.opacity(0.7))
                }
            }
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(message.fromMe ? TG.outgoing : TG.incoming)
        )
    }

    private var moneyBubble: some View {
        let amount = message.transferAmount ?? 0
        let cur = message.transferCurrency ?? .gram
        return VStack(spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "banknote.fill").foregroundStyle(TG.accent)
                Text("Перевод").font(.caption.weight(.medium)).foregroundStyle(.secondary)
            }
            Text("\(Fmt.dec(amount)) \(cur.symbol)")
                .font(.title3.bold())
                .foregroundStyle(.primary)
            HStack(spacing: 4) {
                Text(Fmt.time(message.date)).font(.caption2).foregroundStyle(.secondary)
                if message.fromMe {
                    Image(systemName: "checkmark").font(.caption2).foregroundStyle(TG.accent.opacity(0.7))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(message.fromMe ? TG.outgoing : TG.incoming)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(TG.accent.opacity(0.3), lineWidth: 1))
        )
    }
}
