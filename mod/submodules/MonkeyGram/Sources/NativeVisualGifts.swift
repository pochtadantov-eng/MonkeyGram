import SwiftUI
import UIKit

@available(iOS 16.0, *)
public enum NativeVisualGifts {
    @MainActor private static var pending: [String: GiftReceipt] = [:]
    private static let chatPanelTag = 0x4D4747

    public static var stars: Int64 {
        MainActor.assumeIsolated { Store.shared.wallet.stars }
    }

    private static func chatKey(accountId: Int64, peerId: Int64) -> String {
        "telegram:\(accountId):\(peerId)"
    }

    public static func sendStarGift(accountId: Int64, peerId: Int64, peerName: String,
                                    giftId: Int64, price: Int64, note: String) -> Bool {
        MainActor.assumeIsolated {
            guard (15...100).contains(price) else { return false }
            let key = chatKey(accountId: accountId, peerId: peerId)
            let gift = Gift(id: "telegram:\(giftId)", name: "Подарок за \(price) ⭐", emoji: "🎁",
                            price: price, currency: .stars, tier: .regular, rarity: 0)
            let peer = Peer(id: key, name: peerName, handle: "", bio: "", lastSeen: "",
                            avatarInitial: String(peerName.prefix(1)), hasPremium: false)
            guard let receipt = Store.shared.sendGift(gift, to: peer, delivery: .sent, note: note) else {
                return false
            }
            pending[key] = receipt
            return true
        }
    }

    public static func openCollectibles(from controller: UIViewController, accountId: Int64, peerId: Int64,
                                        peerName: String, onSent: @escaping () -> Void) {
        MainActor.assumeIsolated {
            let key = chatKey(accountId: accountId, peerId: peerId)
            let peer = Peer(id: key, name: peerName, handle: "", bio: "", lastSeen: "",
                            avatarInitial: String(peerName.prefix(1)), hasPremium: false)
            let content = NavigationStack {
                GiftMarketView(peer: peer, collectiblesOnly: true) { gift, delivery, note in
                    guard let receipt = Store.shared.sendGift(gift, to: peer, delivery: delivery, note: note) else {
                        return false
                    }
                    pending[key] = receipt
                    controller.dismiss(animated: true, completion: onSent)
                    return true
                }
            }
            controller.present(UIHostingController(rootView: content.environmentObject(Store.shared)), animated: true)
        }
    }

    public static func showInChat(_ controller: UIViewController, accountId: Int64, peerId: Int64, navigationBottom: CGFloat) {
        MainActor.assumeIsolated {
            let key = chatKey(accountId: accountId, peerId: peerId)
            guard let view = controller.viewIfLoaded, view.window != nil else { return }
            if view.viewWithTag(chatPanelTag) == nil,
               !Store.shared.giftsReceived(by: key).isEmpty {
                attachHistory(to: controller, key: key, navigationBottom: navigationBottom)
            }
            if let receipt = pending.removeValue(forKey: key) {
                playReceipt(receipt, in: controller)
            }
        }
    }

    @MainActor
    private static func attachHistory(to controller: UIViewController, key: String, navigationBottom: CGFloat) {
        let host = UIHostingController(rootView: NativeGiftHistory(key: key).environmentObject(Store.shared))
        host.view.tag = chatPanelTag
        host.view.backgroundColor = .clear
        host.view.translatesAutoresizingMaskIntoConstraints = false
        host.sizingOptions = .intrinsicContentSize
        controller.addChild(host)
        controller.view.addSubview(host.view)
        let safe = controller.view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            host.view.topAnchor.constraint(equalTo: safe.topAnchor, constant: max(8, navigationBottom - controller.view.safeAreaInsets.top + 8)),
            host.view.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            host.view.widthAnchor.constraint(lessThanOrEqualTo: safe.widthAnchor, multiplier: 0.9)
        ])
        host.didMove(toParent: controller)
    }

    @MainActor
    private static func playReceipt(_ receipt: GiftReceipt, in controller: UIViewController) {
        let container = UIViewController()
        let content = GiftSendAnimationView(receipt: receipt) { [weak container] in
            container?.dismiss(animated: false)
        }
        let host = UIHostingController(rootView: content)
        host.view.backgroundColor = .clear
        container.view.backgroundColor = .clear
        container.addChild(host)
        host.view.frame = container.view.bounds
        host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.view.addSubview(host.view)
        host.didMove(toParent: container)
        container.modalPresentationStyle = .overFullScreen
        controller.present(container, animated: false)
    }
}

@available(iOS 16.0, *)
private struct NativeGiftHistory: View {
    @EnvironmentObject private var store: Store
    @State private var expanded = false
    let key: String

    var body: some View {
        Button {
            expanded = true
        } label: {
            Label("Визуальные подарки", systemImage: "gift")
                .font(.footnote.weight(.semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(.regularMaterial, in: Capsule())
        }
        .sheet(isPresented: $expanded) {
            NavigationStack {
                List(store.messages(for: key).reversed().filter { $0.kind == .gift }) { gift in
                    VStack(alignment: .leading, spacing: 6) {
                        Label(gift.text, systemImage: "gift")
                        if let note = gift.giftNote { Text(note) }
                        Text(gift.date, style: .date).font(.caption).foregroundStyle(.secondary)
                    }
                }
                .navigationTitle("Визуальные подарки")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Готово") { expanded = false }
                    }
                }
            }
        }
    }
}
