import Foundation
import SwiftData

enum PersistenceBootstrap {
    private static let migrationFlagKey = "persistence.swiftDataV1"

    @MainActor
    static func migrateIfNeeded(context: ModelContext, preferences: UserPreferencesStore) {
        guard !UserDefaults.standard.bool(forKey: migrationFlagKey) else { return }

        let legacyPlaces = preferences.savedLocations
        if legacyPlaces.isEmpty == false {
            let existingCount = (try? context.fetchCount(FetchDescriptor<PlaceRecord>())) ?? 0
            if existingCount == 0 {
                for (index, place) in legacyPlaces.enumerated() {
                    context.insert(PlaceRecord.from(place, sortOrder: index))
                }
            }
        }

        if let data = UserDefaults.standard.data(forKey: "verdictHistoryByDay"),
           let entries = try? JSONDecoder().decode([DailyVerdictEntry].self, from: data) {
            let existingHistory = (try? context.fetchCount(FetchDescriptor<VerdictHistoryRecord>())) ?? 0
            if existingHistory == 0 {
                for entry in entries {
                    context.insert(
                        VerdictHistoryRecord(
                            dayKey: entry.dayKey,
                            locationID: entry.locationID,
                            verdict: entry.verdict,
                            recordedAt: entry.recordedAt
                        )
                    )
                }
            }
        }

        try? context.save()
        UserDefaults.standard.set(true, forKey: migrationFlagKey)
    }
}