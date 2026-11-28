import Foundation
import WidgetKit
import AirDayCore

enum WidgetDataWriter {
    static func update(from cache: ForecastCache, locationName: String, isPro: Bool, profile: SensitivityProfile) {
        let tempF = cache.snapshot.temperatureCelsius.map { VerdictEngine.celsiusToFahrenheit($0) }
        let snapshot = WidgetSnapshot(
            fetchedAt: cache.fetchedAt,
            locationName: locationName,
            verdict: cache.verdict,
            isPro: isPro,
            usAQI: cache.snapshot.usAQI,
            temperatureFahrenheit: tempF,
            precipMmNext3h: cache.snapshot.hourlyPrecipMmNext3h,
            bestTimeSummary: cache.bestTime?.summary,
            sensitivityProfileRaw: profile.rawValue
        )
        WidgetSnapshotStore.save(snapshot)
        reloadWidgetTimelines()
    }

    static func applyProStatusOnly(isPro: Bool) {
        guard var existing = WidgetSnapshotStore.loadBestEffort() else {
            reloadWidgetTimelines()
            return
        }
        existing.isPro = isPro
        WidgetSnapshotStore.save(existing)
        reloadWidgetTimelines()
    }

    static func reloadWidgetTimelines() {
        WidgetCenter.shared.reloadTimelines(ofKind: WidgetSnapshot.widgetKind)
    }
}