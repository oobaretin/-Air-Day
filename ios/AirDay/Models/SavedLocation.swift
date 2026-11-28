import Foundation
import CoreLocation

struct SavedLocation: Codable, Identifiable, Equatable, Sendable {
    var id: UUID
    var displayName: String
    var latitude: Double
    var longitude: Double
    var isCurrentDevice: Bool
    /// When set, place was added via ZIP geocoding.
    var addedByPostalCode: Bool

    init(
        id: UUID = UUID(),
        displayName: String,
        latitude: Double,
        longitude: Double,
        isCurrentDevice: Bool = false,
        addedByPostalCode: Bool = false
    ) {
        self.id = id
        self.displayName = displayName
        self.latitude = latitude
        self.longitude = longitude
        self.isCurrentDevice = isCurrentDevice
        self.addedByPostalCode = addedByPostalCode
    }

    static func from(
        _ coordinate: CLLocationCoordinate2D,
        name: String,
        isCurrent: Bool,
        addedByPostalCode: Bool = false
    ) -> SavedLocation {
        SavedLocation(
            displayName: name,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            isCurrentDevice: isCurrent,
            addedByPostalCode: addedByPostalCode
        )
    }

    private enum CodingKeys: String, CodingKey {
        case id, displayName, latitude, longitude, isCurrentDevice, addedByPostalCode
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        displayName = try c.decode(String.self, forKey: .displayName)
        latitude = try c.decode(Double.self, forKey: .latitude)
        longitude = try c.decode(Double.self, forKey: .longitude)
        isCurrentDevice = try c.decode(Bool.self, forKey: .isCurrentDevice)
        addedByPostalCode = try c.decodeIfPresent(Bool.self, forKey: .addedByPostalCode) ?? false
    }
}