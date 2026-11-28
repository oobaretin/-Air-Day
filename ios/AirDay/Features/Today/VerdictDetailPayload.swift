import Foundation
import AirDayCore

struct VerdictDetailPayload: Identifiable, Hashable {
    let id: String
    let cache: ForecastCache
    let locationName: String
    let profile: SensitivityProfile

    init(cache: ForecastCache, locationName: String, profile: SensitivityProfile) {
        self.cache = cache
        self.locationName = locationName
        self.profile = profile
        id = "\(cache.locationID.uuidString)-\(Int(cache.fetchedAt.timeIntervalSince1970))"
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: VerdictDetailPayload, rhs: VerdictDetailPayload) -> Bool {
        lhs.id == rhs.id
    }
}