import Foundation
import AirDayCore

enum WidgetDataWriter {
    static func update(from cache: ForecastCache, locationName: String, isPro: Bool) {
        guard let defaults = UserDefaults(suiteName: AirDayAppGroup.identifier) else { return }
        defaults.set(isPro, forKey: "widgetIsPro")
        defaults.set(cache.verdict.rawValue, forKey: "widgetVerdict")
        defaults.set(locationName, forKey: "widgetLocationName")
        defaults.set(cache.snapshot.usAQI ?? -1, forKey: "widgetAQI")
        if let temp = cache.snapshot.temperatureCelsius {
            defaults.set(VerdictEngine.celsiusToFahrenheit(temp), forKey: "widgetTempF")
        }
        defaults.set(cache.snapshot.hourlyPrecipMmNext3h, forKey: "widgetPrecip3h")
        defaults.set(cache.fetchedAt.timeIntervalSince1970, forKey: "widgetUpdatedAt")
        if let summary = cache.bestTime?.summary {
            defaults.set(summary, forKey: "widgetBestTime")
        } else {
            defaults.removeObject(forKey: "widgetBestTime")
        }
    }

    /// Basic verdict for all users; detailed metrics when Pro.
    static func clearProFields() {
        guard let defaults = UserDefaults(suiteName: AirDayAppGroup.identifier) else { return }
        defaults.set(false, forKey: "widgetIsPro")
    }
}