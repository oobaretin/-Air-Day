import Foundation
import AirDayCore

protocol AlertRuleRepository: AnyObject {
    func fetchAll() throws -> [AlertRule]
    func replaceAll(_ rules: [AlertRule]) throws
    func deleteAll() throws
}