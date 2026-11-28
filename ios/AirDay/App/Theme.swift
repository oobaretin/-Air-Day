import SwiftUI
import AirDayCore

enum AirDayTheme {
    static let accent = Color(red: 0.12, green: 0.55, blue: 0.48)
    static let caution = Color.orange
    static let stayIn = Color(red: 0.85, green: 0.25, blue: 0.28)
    static let go = accent

    enum Spacing {
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
    }

    static let cardRadius: CGFloat = 16
    static let metricRadius: CGFloat = 12

    static func color(for verdict: OutdoorVerdict) -> Color {
        switch verdict {
        case .go: return go
        case .caution: return caution
        case .stayIn: return stayIn
        }
    }

    static func verdictSymbol(_ verdict: OutdoorVerdict) -> String {
        switch verdict {
        case .go: return "figure.run"
        case .caution: return "exclamationmark.triangle.fill"
        case .stayIn: return "house.fill"
        }
    }

    static func precipDescription(mmNext3h: Double) -> String {
        let inches = mmNext3h / 25.4
        if mmNext3h < 0.5 { return "Dry next 3 hours" }
        if inches < 0.1 { return "Drizzle possible" }
        return String(format: "~%.2f in rain (3h)", inches)
    }
}