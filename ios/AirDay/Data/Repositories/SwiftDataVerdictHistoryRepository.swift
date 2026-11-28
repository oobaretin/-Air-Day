import Foundation
import SwiftData
import AirDayCore

@MainActor
final class SwiftDataVerdictHistoryRepository: VerdictHistoryRepository {
    private let context: ModelContext
    private let maxDays = 14

    init(context: ModelContext) {
        self.context = context
    }

    func record(verdict: OutdoorVerdict, locationID: UUID, on date: Date, calendar: Calendar) {
        let dayKey = Self.dayKey(for: date, calendar: calendar)
        let key = VerdictHistoryRecord.composeKey(dayKey: dayKey, locationID: locationID)
        if let existing = try? fetchRecord(dayLocationKey: key) {
            context.delete(existing)
        }
        context.insert(VerdictHistoryRecord(dayKey: dayKey, locationID: locationID, verdict: verdict, recordedAt: date))
        trimOldEntries()
        try? context.save()
    }

    func weekTotals(for locationID: UUID, calendar: Calendar) -> (go: Int, caution: Int, stayIn: Int) {
        let keys = (0..<7).compactMap { offset -> String? in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: .now) else { return nil }
            return Self.dayKey(for: day, calendar: calendar)
        }
        let entries = loadAll().filter { $0.locationID == locationID && keys.contains($0.dayKey) }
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

    func recentEntries(for locationID: UUID, limit: Int) -> [DailyVerdictEntry] {
        loadAll()
            .filter { $0.locationID == locationID }
            .sorted { $0.dayKey > $1.dayKey }
            .prefix(limit)
            .map { $0.toEntry() }
    }

    func deleteAll() {
        let records = (try? context.fetch(FetchDescriptor<VerdictHistoryRecord>())) ?? []
        records.forEach { context.delete($0) }
        try? context.save()
    }

    private func loadAll() -> [VerdictHistoryRecord] {
        (try? context.fetch(FetchDescriptor<VerdictHistoryRecord>())) ?? []
    }

    private func fetchRecord(dayLocationKey: String) throws -> VerdictHistoryRecord? {
        let key = dayLocationKey
        var descriptor = FetchDescriptor<VerdictHistoryRecord>(
            predicate: #Predicate { $0.dayLocationKey == key }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    private func trimOldEntries() {
        var descriptor = FetchDescriptor<VerdictHistoryRecord>(sortBy: [SortDescriptor(\.dayKey, order: .reverse)])
        guard let records = try? context.fetch(descriptor), records.count > maxDays else { return }
        for record in records.dropFirst(maxDays) {
            context.delete(record)
        }
    }

    private static func dayKey(for date: Date, calendar: Calendar) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}