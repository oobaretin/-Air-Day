import XCTest
@testable import AirDayCore

final class WidgetSnapshotTests: XCTestCase {
    func testRoundTripEncodeDecode() throws {
        let original = WidgetSnapshot(
            fetchedAt: Date(timeIntervalSince1970: 1_700_000_000),
            locationName: "78701 · Austin, TX",
            verdict: .go,
            isPro: true,
            usAQI: 42,
            temperatureFahrenheit: 72,
            precipMmNext3h: 0.5,
            bestTimeSummary: "Best 7–10 AM",
            sensitivityProfileRaw: SensitivityProfile.runner.rawValue
        )
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(WidgetSnapshot.self, from: data)
        XCTAssertEqual(decoded, original)
    }

    func testFreeTierHidesMetrics() {
        let snap = WidgetSnapshot(
            fetchedAt: .now,
            locationName: "Home",
            verdict: .caution,
            isPro: false,
            usAQI: 90,
            temperatureFahrenheit: 80,
            precipMmNext3h: 2,
            bestTimeSummary: "Best 5 PM"
        )
        XCTAssertNil(snap.displayAQI)
        XCTAssertNil(snap.displayTempF)
        XCTAssertNil(snap.displayBestTime)
    }
}