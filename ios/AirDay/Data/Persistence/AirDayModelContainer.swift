import SwiftData

enum AirDayModelContainer {
    static let shared: ModelContainer = {
        do {
            return try ModelContainer(for: PlaceRecord.self, VerdictHistoryRecord.self)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
}