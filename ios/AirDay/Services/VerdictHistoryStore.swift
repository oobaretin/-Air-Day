import Foundation
import AirDayCore

struct DailyVerdictEntry: Codable, Equatable, Identifiable {
    var id: String { dayKey }
    var dayKey: String
    var locationID: UUID
    var verdict: OutdoorVerdict
    var recordedAt: Date
}

/// Facade over `VerdictHistoryRepository` (SwiftData in production).
enum VerdictHistoryStore {
    private static var repository: VerdictHistoryRepository?
    private static let legacyKey = "verdictHistoryByDay"
    private static let maxDays = 14

    static func configure(_ repository: VerdictHistoryRepository) {
        self.repository = repository
    }

    static func record(verdict: OutdoorVerdict, locationID: UUID, on date: Date = .now, calendar: Calendar = .current) {
        if let repository {
            repository.record(verdict: verdict, locationID: locationID, on: date, calendar: calendar)
            return
        }
        legacyRecord(verdict: verdict, locationID: locationID, on: date, calendar: calendar)
    }

    static func weekTotals(for locationID: UUID, calendar: Calendar = .current) -> (go: Int, caution: Int, stayIn: Int) {
        repository?.weekTotals(for: locationID, calendar: calendar) ?? legacyWeekTotals(for: locationID, calendar: calendar)
    }

    static func recentEntries(for locationID: UUID, limit: Int = 7) -> [DailyVerdictEntry] {
        repository?.recentEntries(for: locationID, limit: limit) ?? legacyRecentEntries(for: locationID, limit: limit)
    }

    // MARK: - Legacy UserDefaults (fallback if repository not configured)

    private static func legacyRecord(verdict: OutdoorVerdict, locationID: UUID, on date: Date, calendar: Calendar) {
        let dayKey = dayKey(for: date, calendar: calendar)
        var entries = legacyLoad()
        entries.removeAll { $0.dayKey == dayKey && $0.locationID == locationID }
        entries.append(
            DailyVerdictEntry(
                dayKey: dayKey,
                locationID: locationID,
                verdict: verdict,
                recordedAt: date
            )
        )
        entries.sort { $0.dayKey > $1.dayKey }
        if entries.count > maxDays {
            entries = Array(entries.prefix(maxDays))
        }
        legacySave(entries)
    }

    private static func legacyWeekTotals(for locationID: UUID, calendar: Calendar) -> (go: Int, caution: Int, stayIn: Int) {
        let keys = (0..<7).compactMap { offset -> String? in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: .now) else { return nil }
            return dayKey(for: day, calendar: calendar)
        }
        let entries = legacyLoad().filter { $0.locationID == locationID && keys.contains($0.dayKey) }
        var go = 0, caution = 0, stayIn = 0
        for entry in entries {
            switch entry.verdict {
            case .go: go += 1
            case .caution: caution += 1
            case .stayIn: stayIn += 1
            }
        }
        return (go, caution, stayIn)
    }

    private static func legacyRecentEntries(for locationID: UUID, limit: Int) -> [DailyVerdictEntry] {
        legacyLoad()
            .filter { $0.locationID == locationID }
            .sorted { $0.dayKey > $1.dayKey }
            .prefix(limit)
            .map { $0 }
    }

    private static func dayKey(for date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    private static func legacyLoad() -> [DailyVerdictEntry] {
        guard let data = UserDefaults.standard.data(forKey: legacyKey),
              let decoded = try? JSONDecoder().decode([DailyVerdictEntry].self, from: data) else {
            return []
        }
        return decoded
    }

    private static func legacySave(_ entries: [DailyVerdictEntry]) {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        UserDefaults.standard.set(data, forKey: legacyKey)
    }
}