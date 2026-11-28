import Foundation
import AirDayCore

/// Lightweight UserDefaults for prefs + forecast cache. Places, history, and alert rules live in SwiftData.
final class UserPreferencesStore {
    static let shared = UserPreferencesStore()
    private let defaults: UserDefaults

    private enum Keys {
        static let onboarding = "onboardingComplete"
        static let sensitivity = "sensitivity"
        static let notifications = "notificationsEnabled"
        static let locations = "savedLocations"
        static let selectedLocation = "selectedLocationID"
        static let alertRules = "alertRules"
        static let forecastCache = "forecastCache"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    var onboardingComplete: Bool {
        get { defaults.bool(forKey: Keys.onboarding) }
        set { defaults.set(newValue, forKey: Keys.onboarding) }
    }

    var sensitivity: SensitivityProfile {
        get {
            guard let raw = defaults.string(forKey: Keys.sensitivity),
                  let profile = SensitivityProfile(rawValue: raw) else {
                return .parent
            }
            return profile
        }
        set { defaults.set(newValue.rawValue, forKey: Keys.sensitivity) }
    }

    var notificationsEnabled: Bool {
        get { defaults.bool(forKey: Keys.notifications) }
        set { defaults.set(newValue, forKey: Keys.notifications) }
    }

    /// Migration-only read for `PersistenceBootstrap`.
    var legacySavedLocations: [SavedLocation] {
        decode([SavedLocation].self, forKey: Keys.locations) ?? []
    }

    /// Migration-only read for `PersistenceBootstrap`.
    var legacyAlertRules: [AlertRule] {
        decode([AlertRule].self, forKey: Keys.alertRules) ?? defaultAlertRules()
    }

    var selectedLocationID: UUID? {
        get {
            guard let raw = defaults.string(forKey: Keys.selectedLocation) else { return nil }
            return UUID(uuidString: raw)
        }
        set {
            if let id = newValue {
                defaults.set(id.uuidString, forKey: Keys.selectedLocation)
            } else {
                defaults.removeObject(forKey: Keys.selectedLocation)
            }
        }
    }

    func loadForecastCache() -> ForecastCache? {
        decode(ForecastCache.self, forKey: Keys.forecastCache)
    }

    func saveForecastCache(_ cache: ForecastCache) {
        encode(cache, forKey: Keys.forecastCache)
    }

    func clearForecastCache() {
        defaults.removeObject(forKey: Keys.forecastCache)
    }

    func clearLegacySavedLocations() {
        defaults.removeObject(forKey: Keys.locations)
    }

    func clearLegacyAlertRules() {
        defaults.removeObject(forKey: Keys.alertRules)
    }

    /// Removes leftover JSON blobs (e.g. after reset).
    func clearLegacyPlaceAndAlertKeys() {
        clearLegacySavedLocations()
        clearLegacyAlertRules()
    }

    static func defaultAlertRules() -> [AlertRule] {
        [AlertRule(name: "AQI above 100", aqiThreshold: 100)]
    }

    private func defaultAlertRules() -> [AlertRule] {
        Self.defaultAlertRules()
    }

    private func encode<T: Encodable>(_ value: T, forKey key: String) {
        if let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    private func decode<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}