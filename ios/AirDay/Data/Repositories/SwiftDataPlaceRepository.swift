import Foundation
import SwiftData

@MainActor
final class SwiftDataPlaceRepository: PlaceRepository {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func fetchAll() throws -> [SavedLocation] {
        var descriptor = FetchDescriptor<PlaceRecord>(sortBy: [SortDescriptor(\.sortOrder), SortDescriptor(\.displayName)])
        let records = try context.fetch(descriptor)
        return records.map { $0.toSavedLocation() }
    }

    func insert(_ location: SavedLocation) throws {
        let existing = try fetchRecord(id: location.id)
        if let existing {
            existing.displayName = location.displayName
            existing.latitude = location.latitude
            existing.longitude = location.longitude
            existing.isCurrentDevice = location.isCurrentDevice
            existing.addedByPostalCode = location.addedByPostalCode
        } else {
            let order = (try context.fetchCount(FetchDescriptor<PlaceRecord>()))
            context.insert(PlaceRecord.from(location, sortOrder: order))
        }
        try context.save()
    }

    func remove(id: UUID) throws {
        if let record = try fetchRecord(id: id) {
            context.delete(record)
            try context.save()
            try renumberSortOrder()
        }
    }

    func deleteAll() throws {
        let records = try context.fetch(FetchDescriptor<PlaceRecord>())
        records.forEach { context.delete($0) }
        try context.save()
    }

    private func fetchRecord(id: UUID) throws -> PlaceRecord? {
        let targetID = id
        var descriptor = FetchDescriptor<PlaceRecord>(
            predicate: #Predicate { $0.id == targetID }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    private func renumberSortOrder() throws {
        var descriptor = FetchDescriptor<PlaceRecord>(sortBy: [SortDescriptor(\.sortOrder)])
        let records = try context.fetch(descriptor)
        for (index, record) in records.enumerated() {
            record.sortOrder = index
        }
        try context.save()
    }
}