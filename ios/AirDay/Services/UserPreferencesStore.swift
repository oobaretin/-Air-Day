import Foundation
import AirDayCore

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

    var savedLocations: [SavedLocation] {
        get { decode([SavedLocation].self, forKey: Keys.locations) ?? [] }
        set { encode(newValue, forKey: Keys.locations) }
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

    var alertRules: [AlertRule] {
        get { decode([AlertRule].self, forKey: Keys.alertRules) ?? defaultAlertRules() }
        set { encode(newValue, forKey: Keys.alertRules) }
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

    private func defaultAlertRules() -> [AlertRule] {
        [AlertRule(name: "AQI above 100", aqiThreshold: 100)]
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