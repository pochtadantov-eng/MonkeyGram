import SwiftUI

@available(iOS 16.0, *)
struct ChatsListView: View {
    @EnvironmentObject var store: Store
    @State private var searchText = ""

    private var filtered: [Peer] {
        if searchText.isEmpty { return store.peers }
        return store.peers.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        List {
            ForEach(filtered) { peer in
                NavigationLink(destination: ChatView(peer: peer)) {
                    ChatRow(peer: peer)
                }
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
            }
        }
        .listStyle(.plain)
        .searchable(text: $searchText, prompt: "Поиск")
        .navigationTitle("Чаты")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Image(systemName: "square.and.pencil").foregroundStyle(TG.accent)
            }
        }
    }
}

@available(iOS 16.0, *)
struct ChatRow: View {
    @EnvironmentObject var store: Store
    let peer: Peer

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            AvatarView(peer: peer, size: 52)
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(peer.name).font(.body.weight(.semibold))
                    if peer.hasPremium {
                        Image(systemName: "star.fill").font(.caption2).foregroundStyle(TG.stars)
                    }
                    Spacer()
                    if let last = store.lastMessage(for: peer.id) {
                        Text(Fmt.time(last.date)).font(.caption).foregroundStyle(.secondary)
                    }
                }
                HStack {
                    Text(previewText).font(.subheadline).foregroundStyle(.secondary).lineLimit(2)
                    Spacer()
                }
            }
        }
    }

    private var previewText: String {
        guard let last = store.lastMessage(for: peer.id) else { return "Нет сообщений" }
        switch last.kind {
        case .text:  return store.displayText(for: last)
        case .gift:  return "🎁 \(last.text)"
        case .money: return "💸 Перевод \(last.text)"
        }
    }
}
