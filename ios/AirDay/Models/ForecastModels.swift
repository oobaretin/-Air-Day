import Foundation
import AirDayCore

struct WeatherSnapshot: Codable, Equatable, Sendable {
    var temperatureCelsius: Double?
    var usAQI: Int?
    var hourlyPrecipMmNext3h: Double
    var hourlyPrecipProbabilityMax: Int?
    var timezoneIdentifier: String?
}

struct ForecastCache: Codable, Equatable, Sendable {
    var locationID: UUID
    var fetchedAt: Date
    var snapshot: WeatherSnapshot
    var verdict: OutdoorVerdict
    var reasons: [VerdictReason]
    var bestTime: BestTimePresentation?

    static let freshInterval: TimeInterval = 45 * 60

    func isFresh(for locationID: UUID) -> Bool {
        guard self.locationID == locationID else { return false }
        return Date().timeIntervalSince(fetchedAt) < Self.freshInterval
    }
}