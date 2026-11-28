import Foundation
import SwiftData
import AirDayCore

@Model
final class VerdictHistoryRecord {
    @Attribute(.unique) var dayLocationKey: String
    var dayKey: String
    var locationID: UUID
    var verdictRaw: String
    var recordedAt: Date

    init(dayKey: String, locationID: UUID, verdict: OutdoorVerdict, recordedAt: Date) {
        self.dayKey = dayKey
        self.locationID = locationID
        self.verdictRaw = verdict.rawValue
        self.recordedAt = recordedAt
        dayLocationKey = Self.composeKey(dayKey: dayKey, locationID: locationID)
    }

    var verdict: OutdoorVerdict {
        OutdoorVerdict(rawValue: verdictRaw) ?? .caution
    }

    func toEntry() -> DailyVerdictEntry {
        DailyVerdictEntry(
            dayKey: dayKey,
            locationID: locationID,
            verdict: verdict,
            recordedAt: recordedAt
        )
    }

    static func composeKey(dayKey: String, locationID: UUID) -> String {
        "\(dayKey)|\(locationID.uuidString)"
    }
}