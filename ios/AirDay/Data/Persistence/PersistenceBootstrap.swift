import Foundation
import SwiftData
import AirDayCore

enum PersistenceBootstrap {
    private static let migrationFlagKey = "persistence.swiftDataV1"
    private static let alertRulesMigrationKey = "persistence.swiftData.alertRules"

    @MainActor
    static func migrateIfNeeded(context: ModelContext, preferences: UserPreferencesStore) {
        migratePlacesAndHistoryIfNeeded(context: context, preferences: preferences)
        migrateAlertRulesIfNeeded(context: context, preferences: preferences)
    }

    private static func migratePlacesAndHistoryIfNeeded(context: ModelContext, preferences: UserPreferencesStore) {
        guard !UserDefaults.standard.bool(forKey: migrationFlagKey) else { return }

        let legacyPlaces = preferences.legacySavedLocations
        if !legacyPlaces.isEmpty {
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
        preferences.clearLegacySavedLocations()
    }

    private static func migrateAlertRulesIfNeeded(context: ModelContext, preferences: UserPreferencesStore) {
        guard !UserDefaults.standard.bool(forKey: alertRulesMigrationKey) else { return }

        let existing = (try? context.fetchCount(FetchDescriptor<AlertRuleRecord>())) ?? 0
        if existing == 0 {
            let legacy = preferences.legacyAlertRules
            for (index, rule) in legacy.enumerated() {
                context.insert(AlertRuleRecord.from(rule, sortOrder: index))
            }
            try? context.save()
        }

        UserDefaults.standard.set(true, forKey: alertRulesMigrationKey)
        preferences.clearLegacyAlertRules()
    }
}