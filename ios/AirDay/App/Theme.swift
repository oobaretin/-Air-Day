import SwiftUI
import AirDayCore

/// Backward-compatible theme aliases → `AirDayDesign` tokens.
enum AirDayTheme {
    static let accent = AirDayDesign.Colors.accent
    static let caution = AirDayDesign.Colors.caution
    static let stayIn = AirDayDesign.Colors.stayIn
    static let go = accent

    enum Spacing {
        static let xs = AirDayDesign.Spacing.xs
        static let sm = AirDayDesign.Spacing.sm
        static let md = AirDayDesign.Spacing.md
        static let lg = AirDayDesign.Spacing.lg
    }

    static let cardRadius = AirDayDesign.Radius.card
    static let metricRadius = AirDayDesign.Radius.metric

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