import XCTest
@testable import AirDayCore

final class BestTimeFinderTests: XCTestCase {
    func testPicksLongestGoStretch() {
        let points: [HourlyOutdoorPoint] = [
            HourlyOutdoorPoint(hourOffset: 0, conditions: .init(usAQI: 120, temperatureCelsius: 22, precipMmNext3Hours: 0)),
            HourlyOutdoorPoint(hourOffset: 1, conditions: .init(usAQI: 40, temperatureCelsius: 20, precipMmNext3Hours: 0)),
            HourlyOutdoorPoint(hourOffset: 2, conditions: .init(usAQI: 35, temperatureCelsius: 21, precipMmNext3Hours: 0)),
            HourlyOutdoorPoint(hourOffset: 3, conditions: .init(usAQI: 150, temperatureCelsius: 22, precipMmNext3Hours: 0)),
        ]
        let window = BestTimeFinder.recommend(points: points, profile: .parent)
        XCTAssertEqual(window?.verdict, .go)
        XCTAssertEqual(window?.startHourOffset, 1)
        XCTAssertEqual(window?.endHourOffset, 2)
    }
}