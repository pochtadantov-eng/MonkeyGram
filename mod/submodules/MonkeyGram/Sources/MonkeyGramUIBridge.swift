import UIKit
import SwiftUI

@available(iOS 16.0, *)
@MainActor
@objc(MonkeyGramUIBridge) public final class MonkeyGramUIBridge: NSObject {
    private static let installedWindows = NSHashTable<UIWindow>.weakObjects()
    private static var presenting = false

    @objc public static func installOverlayInWindow(_ window: UIWindow) {
        guard !installedWindows.contains(window) else { return }
        installedWindows.add(window)

        DispatchQueue.main.async {
            attach(to: window)
        }
    }

    private static func attach(to window: UIWindow) {
        let button = MonkeyGramFloatingButton()
        button.translatesAutoresizingMaskIntoConstraints = false
        window.addSubview(button)
        NSLayoutConstraint.activate([
            button.topAnchor.constraint(equalTo: window.safeAreaLayoutGuide.topAnchor, constant: 80),
            button.trailingAnchor.constraint(equalTo: window.trailingAnchor, constant: -10),
            button.widthAnchor.constraint(equalToConstant: 56),
            button.heightAnchor.constraint(equalToConstant: 56)
        ])

        button.onTap = { [weak window] in
            guard let window = window else { return }
            presentMonkeyGram(from: window)
        }
    }

    private static func presentMonkeyGram(from window: UIWindow) {
        guard !presenting else { return }
        guard let root = topViewController(for: window) else { return }
        presenting = true

        let host = UIHostingController(
            rootView: MonkeyGramRootHost(onClose: {
                root.dismiss(animated: true) { presenting = false }
            })
        )
        host.modalPresentationStyle = .fullScreen
        root.present(host, animated: true)
    }

    private static func topViewController(for window: UIWindow) -> UIViewController? {
        var vc = window.rootViewController
        while let presented = vc?.presentedViewController {
            vc = presented
        }
        return vc
    }
}

@available(iOS 16.0, *)
@MainActor
private struct MonkeyGramRootHost: View {
    @StateObject private var store = Store.shared
    var onClose: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            RootTabView()
                .environmentObject(store)
                .tint(TG.accent)
            Button {
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .padding(10)
                    .background(.ultraThinMaterial, in: Circle())
            }
            .padding(.leading, 14)
            .padding(.top, 14)
        }
    }
}

final class MonkeyGramFloatingButton: UIButton {
    var onTap: (() -> Void)?

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    private func configure() {
        setTitle("🐒", for: .normal)
        titleLabel?.font = .systemFont(ofSize: 26)
        backgroundColor = UIColor(red: 0.16, green: 0.56, blue: 0.95, alpha: 0.95)
        layer.cornerRadius = 28
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowRadius = 6
        layer.shadowOpacity = 0.3
        layer.shadowOffset = CGSize(width: 0, height: 3)
        addTarget(self, action: #selector(tapped), for: .touchUpInside)
        let pan = UIPanGestureRecognizer(target: self, action: #selector(dragged(_:)))
        addGestureRecognizer(pan)
        accessibilityLabel = "Open MonkeyGram"
    }

    @objc private func tapped() { onTap?() }

    @objc private func dragged(_ gr: UIPanGestureRecognizer) {
        guard let parent = superview else { return }
        let t = gr.translation(in: parent)
        var newCenter = CGPoint(x: center.x + t.x, y: center.y + t.y)
        let half = bounds.width / 2
        let safe = parent.safeAreaInsets
        newCenter.x = max(half + 4, min(newCenter.x, parent.bounds.width - half - 4))
        newCenter.y = max(half + safe.top, min(newCenter.y, parent.bounds.height - half - safe.bottom - 4))
        center = newCenter
        gr.setTranslation(.zero, in: parent)
    }
}
