import Foundation
import SwiftData
import AirDayCore

@MainActor
final class SwiftDataAlertRuleRepository: AlertRuleRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchAll() throws -> [AlertRule] {
        var descriptor = FetchDescriptor<AlertRuleRecord>(sortBy: [SortDescriptor(\.sortOrder)])
        let records = try context.fetch(descriptor)
        return records.map { $0.toAlertRule() }
    }

    func replaceAll(_ rules: [AlertRule]) throws {
        let existing = try context.fetch(FetchDescriptor<AlertRuleRecord>())
        existing.forEach { context.delete($0) }
        for (index, rule) in rules.enumerated() {
            context.insert(AlertRuleRecord.from(rule, sortOrder: index))
        }
        try context.save()
    }

    func deleteAll() throws {
        let existing = try context.fetch(FetchDescriptor<AlertRuleRecord>())
        existing.forEach { context.delete($0) }
        try context.save()
    }
}