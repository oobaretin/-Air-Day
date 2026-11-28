import XCTest
@testable import AirDayCore

final class USAQICategoryTests: XCTestCase {
    func testEPABands() {
        XCTAssertEqual(USAQICategory.label(for: 42), "Good")
        XCTAssertEqual(USAQICategory.label(for: 75), "Moderate")
        XCTAssertEqual(USAQICategory.label(for: 120), "Unhealthy for sensitive groups")
        XCTAssertEqual(USAQICategory.label(for: 180), "Unhealthy")
        XCTAssertEqual(USAQICategory.label(for: 250), "Very unhealthy")
        XCTAssertEqual(USAQICategory.label(for: 350), "Hazardous")
    }
}