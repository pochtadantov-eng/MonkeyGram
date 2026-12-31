import SwiftUI
import UIKit

@available(iOS 16.0, *)
enum TG {
    static let accent = Color(red: 0.39, green: 0.26, blue: 0.73)
    static let outgoing = Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.25, green: 0.20, blue: 0.40, alpha: 1)
            : UIColor(red: 0.91, green: 0.87, blue: 1.0, alpha: 1)
    })
    static let incoming = Color(.systemBackground)
    static let bg = Color(.systemGroupedBackground)
    static let chatBg = Color(.systemGroupedBackground)
    static let stars = Color(red: 0.98, green: 0.72, blue: 0.08)
    static let ton = Color(red: 0.00, green: 0.52, blue: 0.84)
    static let gram = Color(red: 0.26, green: 0.62, blue: 0.95)
    static let danger = Color(red: 0.94, green: 0.33, blue: 0.31)
    static let separator = Color(.separator)

    static let giftGradient = LinearGradient(
        colors: [Color(red: 1.0, green: 0.52, blue: 0.68), Color(red: 1.0, green: 0.78, blue: 0.36)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let tonGradient = LinearGradient(
        colors: [Color(red: 0.00, green: 0.52, blue: 0.84), Color(red: 0.14, green: 0.72, blue: 0.95)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let starsGradient = LinearGradient(
        colors: [Color(red: 1.0, green: 0.78, blue: 0.08), Color(red: 1.0, green: 0.56, blue: 0.08)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

enum Fmt {
    static let intFmt: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = " "
        return f
    }()

    static let decFmt: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.groupingSeparator = " "
        f.maximumFractionDigits = 9
        f.minimumFractionDigits = 2
        return f
    }()

    static func int(_ v: Int64) -> String { intFmt.string(from: NSNumber(value: v)) ?? "\(v)" }
    static func dec(_ v: Double) -> String { decFmt.string(from: NSNumber(value: v)) ?? "\(v)" }

    static func time(_ d: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "HH:mm"
        return f.string(from: d)
    }

    static func day(_ d: Date) -> String {
        if Calendar.current.isDateInToday(d) { return "сегодня" }
        if Calendar.current.isDateInYesterday(d) { return "вчера" }
        let f = DateFormatter()
        f.dateFormat = "d MMM"
        f.locale = Locale(identifier: "ru_RU")
        return f.string(from: d)
    }
}

@available(iOS 16.0, *)
enum Avatar {
    static let palette: [Color] = [
        Color(red: 0.95, green: 0.42, blue: 0.42),
        Color(red: 0.95, green: 0.62, blue: 0.30),
        Color(red: 0.42, green: 0.75, blue: 0.42),
        Color(red: 0.30, green: 0.62, blue: 0.95),
        Color(red: 0.72, green: 0.42, blue: 0.95),
        Color(red: 0.95, green: 0.42, blue: 0.68)
    ]
    static func color(for seed: String) -> Color {
        let index = seed.hashValue.magnitude % UInt(palette.count)
        return palette[Int(index)]
    }
}
