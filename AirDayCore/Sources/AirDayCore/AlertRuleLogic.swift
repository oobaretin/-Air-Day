import Foundation

public struct AlertRule: Codable, Sendable, Identifiable, Equatable {
    public var id: UUID
    public var name: String
    public var aqiThreshold: Int
    public var enabled: Bool

    public init(id: UUID = UUID(), name: String, aqiThreshold: Int, enabled: Bool = true) {
        self.id = id
        self.name = name
        self.aqiThreshold = aqiThreshold
        self.enabled = enabled
    }
}

public enum AlertRuleLogic {
    public static func shouldTrigger(rule: AlertRule, currentAQI: Int?) -> Bool {
        guard rule.enabled, let aqi = currentAQI else { return false }
        return aqi > rule.aqiThreshold
    }
}