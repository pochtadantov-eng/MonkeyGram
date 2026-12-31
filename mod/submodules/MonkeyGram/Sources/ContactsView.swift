import SwiftUI

@available(iOS 16.0, *)
struct ContactsView: View {
    @EnvironmentObject var store: Store

    var body: some View {
        List {
            Section {
                ForEach(store.peers) { peer in
                    NavigationLink(destination: ChatView(peer: peer, opensProfile: true)) {
                        ContactRow(peer: peer)
                    }
                }
            } header: {
                Text("\(store.peers.count) контактов")
            }
        }
        .navigationTitle("Контакты")
        .listStyle(.insetGrouped)
    }
}

@available(iOS 16.0, *)
struct ContactRow: View {
    let peer: Peer

    var body: some View {
        HStack(spacing: 12) {
            AvatarView(peer: peer, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(peer.name).font(.body.weight(.medium))
                    if peer.hasPremium {
                        Image(systemName: "star.fill").font(.caption2).foregroundStyle(TG.stars)
                    }
                }
                Text(peer.lastSeen).font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}

@available(iOS 16.0, *)
struct AvatarView: View {
    let peer: Peer
    let size: CGFloat

    var body: some View {
        Circle()
            .fill(Avatar.color(for: peer.id))
            .frame(width: size, height: size)
            .overlay(
                Text(peer.avatarInitial)
                    .font(.system(size: size * 0.42, weight: .semibold))
                    .foregroundStyle(.white)
            )
    }
}
