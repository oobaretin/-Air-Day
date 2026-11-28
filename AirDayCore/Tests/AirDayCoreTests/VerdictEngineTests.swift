import XCTest
@testable import AirDayCore

final class VerdictEngineTests: XCTestCase {
    func testIdealConditionsReturnsGo() {
        let conditions = OutdoorConditions(usAQI: 30, temperatureCelsius: 20, precipMmNext3Hours: 0)
        let result = VerdictEngine.evaluate(conditions: conditions, profile: .parent)
        XCTAssertEqual(result.verdict, .go)
    }

    func testAsthmaStricterAQI() {
        let conditions = OutdoorConditions(usAQI: 55, temperatureCelsius: 22, precipMmNext3Hours: 0)
        let asthma = VerdictEngine.evaluate(conditions: conditions, profile: .asthma)
        XCTAssertEqual(asthma.verdict, .caution)

        let parent = VerdictEngine.evaluate(conditions: conditions, profile: .parent)
        XCTAssertEqual(parent.verdict, .go)
    }

    func testStayInHighAQI() {
        let conditions = OutdoorConditions(usAQI: 150, temperatureCelsius: 22, precipMmNext3Hours: 0)
        let result = VerdictEngine.evaluate(conditions: conditions, profile: .parent)
        XCTAssertEqual(result.verdict, .stayIn)
        XCTAssertTrue(result.reasons.contains { $0.kind == .airQuality })
    }

    func testHeatEscalatesRunner() {
        let hotC = VerdictEngine.fahrenheitToCelsius(95)
        let conditions = OutdoorConditions(usAQI: 40, temperatureCelsius: hotC, precipMmNext3Hours: 0)
        let result = VerdictEngine.evaluate(conditions: conditions, profile: .runner)
        XCTAssertEqual(result.verdict, .caution)
    }

    func testHeavyPrecipStayIn() {
        let conditions = OutdoorConditions(usAQI: 40, temperatureCelsius: 18, precipMmNext3Hours: 12)
        let result = VerdictEngine.evaluate(conditions: conditions, profile: .parent)
        XCTAssertEqual(result.verdict, .stayIn)
    }

    func testMissingAQICautions() {
        let conditions = OutdoorConditions(usAQI: nil, temperatureCelsius: 20, precipMmNext3Hours: 0)
        let result = VerdictEngine.evaluate(conditions: conditions, profile: .parent)
        XCTAssertEqual(result.verdict, .caution)
    }

    func testAlertRuleTriggersAboveThreshold() {
        let rule = AlertRule(name: "High AQI", aqiThreshold: 100)
        XCTAssertTrue(AlertRuleLogic.shouldTrigger(rule: rule, currentAQI: 101))
        XCTAssertFalse(AlertRuleLogic.shouldTrigger(rule: rule, currentAQI: 100))
        XCTAssertFalse(AlertRuleLogic.shouldTrigger(rule: AlertRule(name: "Off", aqiThreshold: 50, enabled: false), currentAQI: 200))
    }
}