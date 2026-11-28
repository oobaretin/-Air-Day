import Foundation

/// Shared App Group payload for the Air Day widget (schema v1).
public struct WidgetSnapshot: Codable, Sendable, Equatable {
    public static let schemaVersion = 1
    public static let storageKey = "widgetSnapshot.v1"
    public static let widgetKind = "AirDayWidget"
    public static let staleInterval: TimeInterval = 45 * 60

    public var schemaVersion: Int
    public var fetchedAt: Date
    public var locationName: String
    public var verdict: OutdoorVerdict
    public var isPro: Bool
    public var usAQI: Int?
    public var temperatureFahrenheit: Double?
    public var precipMmNext3h: Double
    public var bestTimeSummary: String?
    public var sensitivityProfileRaw: String?

    public init(
        fetchedAt: Date,
        locationName: String,
        verdict: OutdoorVerdict,
        isPro: Bool,
        usAQI: Int?,
        temperatureFahrenheit: Double?,
        precipMmNext3h: Double,
        bestTimeSummary: String?,
        sensitivityProfileRaw: String? = nil
    ) {
        schemaVersion = Self.schemaVersion
        self.fetchedAt = fetchedAt
        self.locationName = locationName
        self.verdict = verdict
        self.isPro = isPro
        self.usAQI = usAQI
        self.temperatureFahrenheit = temperatureFahrenheit
        self.precipMmNext3h = precipMmNext3h
        self.bestTimeSummary = bestTimeSummary
        self.sensitivityProfileRaw = sensitivityProfileRaw
    }

    public var isFresh: Bool {
        Date().timeIntervalSince(fetchedAt) < Self.staleInterval
    }

    /// Pro exposes metrics; free shows verdict + location only in the widget UI.
    public var displayAQI: Int? {
        guard isPro else { return nil }
        return usAQI
    }

    public var displayTempF: Double? {
        guard isPro else { return nil }
        return temperatureFahrenheit
    }

    public var displayBestTime: String? {
        guard isPro else { return nil }
        return bestTimeSummary
    }

    public var displayPrecipMm3h: Double? {
        guard isPro else { return nil }
        return precipMmNext3h
    }
}

public enum AirDayWidgetPalette {
    public static let goRed = 0.16
    public static let goGreen = 0.62
    public static let goBlue = 0.56

    public static let stayInRed = 0.85
    public static let stayInGreen = 0.28
    public static let stayInBlue = 0.38
}