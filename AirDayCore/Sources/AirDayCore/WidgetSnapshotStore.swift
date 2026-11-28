import Foundation

public enum WidgetSnapshotStore {
    public static func save(_ snapshot: WidgetSnapshot, suiteName: String = AirDayAppGroup.identifier) {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return }
        guard let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: WidgetSnapshot.storageKey)
    }

    public static func load(suiteName: String = AirDayAppGroup.identifier) -> WidgetSnapshot? {
        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = defaults.data(forKey: WidgetSnapshot.storageKey),
              let decoded = try? JSONDecoder().decode(WidgetSnapshot.self, from: data),
              decoded.schemaVersion == WidgetSnapshot.schemaVersion
        else {
            return nil
        }
        return decoded
    }

    /// Reads legacy UserDefaults keys written before schema v1.
    public static func loadLegacy(suiteName: String = AirDayAppGroup.identifier) -> WidgetSnapshot? {
        guard let defaults = UserDefaults(suiteName: suiteName) else { return nil }
        guard defaults.string(forKey: "widgetVerdict") != nil else { return nil }

        let verdictRaw = defaults.string(forKey: "widgetVerdict") ?? OutdoorVerdict.caution.rawValue
        let verdict = OutdoorVerdict(rawValue: verdictRaw) ?? .caution
        let name = defaults.string(forKey: "widgetLocationName") ?? "Air Day"
        let isPro = defaults.bool(forKey: "widgetIsPro")
        let aqiStored = defaults.integer(forKey: "widgetAQI")
        let aqi = aqiStored >= 0 ? aqiStored : nil
        let temp = defaults.object(forKey: "widgetTempF") as? Double
        let precip = defaults.double(forKey: "widgetPrecip3h")
        let bestTime = defaults.string(forKey: "widgetBestTime")
        let updated = defaults.double(forKey: "widgetUpdatedAt")
        let fetchedAt = updated > 0 ? Date(timeIntervalSince1970: updated) : Date()

        return WidgetSnapshot(
            fetchedAt: fetchedAt,
            locationName: name,
            verdict: verdict,
            isPro: isPro,
            usAQI: aqi,
            temperatureFahrenheit: temp,
            precipMmNext3h: precip,
            bestTimeSummary: bestTime
        )
    }

    public static func loadBestEffort(suiteName: String = AirDayAppGroup.identifier) -> WidgetSnapshot? {
        load(suiteName: suiteName) ?? loadLegacy(suiteName: suiteName)
    }
}