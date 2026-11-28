import Foundation
import UserNotifications
import AirDayCore

/// Schedules a one-time local notification when Pro alert rules match current AQI.
enum LocalAlertScheduler {
    static func evaluateAndNotify(rules: [AlertRule], aqi: Int?, notificationsEnabled: Bool, isPro: Bool) {
        guard notificationsEnabled, isPro else { return }
        let matching = rules.filter { AlertRuleLogic.shouldTrigger(rule: $0, currentAQI: aqi) }
        guard let first = matching.first else { return }

        let content = UNMutableNotificationContent()
        content.title = "Air Day"
        content.body = "\(first.name): US AQI is \(aqi ?? 0)."
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: "airday.rule.\(first.id.uuidString)",
            content: content,
            trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        )
        UNUserNotificationCenter.current().add(request)
    }
}