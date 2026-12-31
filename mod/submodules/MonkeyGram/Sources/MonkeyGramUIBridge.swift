import UIKit
import SwiftUI

@available(iOS 16.0, *)
public enum MonkeyGramUIBridge {
    public static func openSettings(from controller: UIViewController) {
        MainActor.assumeIsolated {
            guard controller.presentedViewController == nil else { return }
            let host = UIHostingController(
                rootView: MonkeyGramSettingsHost()
                    .environmentObject(Store.shared)
                    .tint(TG.accent)
            )
            controller.present(host, animated: true)
        }
    }
}

@available(iOS 16.0, *)
private struct MonkeyGramSettingsHost: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            MonkeyGramTabView()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Готово") { dismiss() }
                    }
                }
        }
    }
}
