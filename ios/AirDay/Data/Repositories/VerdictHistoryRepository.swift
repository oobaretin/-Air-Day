import Foundation
import AirDayCore

protocol VerdictHistoryRepository: AnyObject {
    func record(verdict: OutdoorVerdict, locationID: UUID, on date: Date, calendar: Calendar)
    func weekTotals(for locationID: UUID, calendar: Calendar) -> (go: Int, caution: Int, stayIn: Int)
    func recentEntries(for locationID: UUID, limit: Int) -> [DailyVerdictEntry]
    func deleteAll()
}