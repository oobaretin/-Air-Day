import Foundation
import SwiftData
import AirDayCore

@Model
final class AlertRuleRecord {
    @Attribute(.unique) var id: UUID
    var name: String
    var aqiThreshold: Int
    var enabled: Bool
    var sortOrder: Int

    init(id: UUID, name: String, aqiThreshold: Int, enabled: Bool, sortOrder: Int) {
        self.id = id
        self.name = name
        self.aqiThreshold = aqiThreshold
        self.enabled = enabled
        self.sortOrder = sortOrder
    }

    func toAlertRule() -> AlertRule {
        AlertRule(id: id, name: name, aqiThreshold: aqiThreshold, enabled: enabled)
    }

    static func from(_ rule: AlertRule, sortOrder: Int) -> AlertRuleRecord {
        AlertRuleRecord(
            id: rule.id,
            name: rule.name,
            aqiThreshold: rule.aqiThreshold,
            enabled: rule.enabled,
            sortOrder: sortOrder
        )
    }
}